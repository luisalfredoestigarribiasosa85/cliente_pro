require "csv"

module Customers
  class Importer
    Result = Struct.new(:created, :updated, :skipped, :errors, keyword_init: true)

    PHONE_REGEX = /(\+?\d[\d\s().-]{6,}\d)/

    def initialize(user, source)
      @organization = user.organization
      @user = user
      @source = source.to_s
    end

    def call
      result = Result.new(created: 0, updated: 0, skipped: 0, errors: [])

      rows.each_with_index do |row, index|
        attributes = normalize_row(row)
        if attributes[:phone].blank?
          result.skipped += 1
          result.errors << "Línea #{index + 1}: no se pudo detectar un teléfono"
          next
        end

        customer = @organization.customers.find_or_initialize_by(phone: attributes[:phone])
        created = customer.new_record?
        customer.assign_attributes(attributes.except(:phone).merge(phone: attributes[:phone], user: @user))

        if customer.save
          created ? result.created += 1 : result.updated += 1
        else
          result.skipped += 1
          result.errors << "Línea #{index + 1}: #{customer.errors.full_messages.to_sentence}"
        end
      end

      result
    end

    private

    def rows
      parsed_rows = parse_csv_rows
      return parsed_rows if parsed_rows.present?

      parse_plain_rows
    end

    def parse_csv_rows
      return [] if @source.blank?
      return [] unless csv_header_row?

      CSV.parse(@source, headers: true).map do |row|
        row.to_h
      end
    rescue CSV::MalformedCSVError
      []
    end

    def parse_plain_rows
      records = []
      pending_name_lines = []

      @source.each_line do |raw_line|
        line = raw_line.strip
        next if line.blank?

        inline_record = parse_inline_contact(line)
        if inline_record.present?
          records << inline_record
          pending_name_lines.clear
          next
        end

        phone = extract_phone(line)
        if phone.present?
          records << {
            "name" => pending_name_lines.presence&.join(" ") || line.gsub(PHONE_REGEX, "").strip,
            "phone" => phone
          }
          pending_name_lines.clear
        else
          pending_name_lines << line
        end
      end

      if pending_name_lines.any?
        records << { "name" => pending_name_lines.join(" ") }
      end

      records
    end

    def parse_inline_contact(line)
      separators = [",", ";", "|", "\t", " - "]
      separator = separators.find { |candidate| line.include?(candidate) }
      return if separator.blank?

      left, right = line.split(separator, 2).map(&:strip)
      left_phone = extract_phone(left)
      right_phone = extract_phone(right)

      if left_phone.present?
        { "name" => right.presence || left_phone, "phone" => left_phone }
      elsif right_phone.present?
        { "name" => left.presence || right_phone, "phone" => right_phone }
      end
    end

    def normalize_row(row)
      row = row.to_h.transform_keys { |key| key.to_s.downcase.strip }

      name = row["name"].presence || row["nombre"].presence
      phone = extract_phone(row["phone"].presence || row["telefono"].presence || row["teléfono"].presence || row["whatsapp"].presence || row["contact"].presence)
      fallback_phone = extract_phone([name, row.values.join(" ")].join(" "))
      phone ||= fallback_phone

      {
        name: name.presence || phone,
        phone: normalize_phone(phone),
        status: normalize_status(row["status"] || row["estado"]),
        notes: row["notes"] || row["notas"] || row["comment"] || row["comentario"],
        last_contact_date: parse_date(row["last_contact_date"] || row["ultimo_contacto"] || row["último_contacto"])
      }.compact
    end

    def extract_phone(text)
      text.to_s.match(PHONE_REGEX)&.captures&.first
    end

    def normalize_phone(phone)
      phone.to_s.gsub(/[^0-9]/, "")
    end

    def normalize_status(status)
      return if status.blank?

      normalized = status.to_s.downcase.strip
      mapping = {
        "nuevo" => "new",
        "new" => "new",
        "interesado" => "interested",
        "interested" => "interested",
        "frecuente" => "frequent",
        "frequent" => "frequent",
        "perdido" => "lost",
        "lost" => "lost"
      }
      mapping[normalized]
    end

    def parse_date(value)
      return if value.blank?

      Date.parse(value.to_s)
    rescue ArgumentError
      nil
    end

    def phone_like?(value)
      value.present? && value.match?(PHONE_REGEX)
    end

    def csv_header_row?
      first_line = @source.lines.first.to_s.downcase
      first_line.include?("name") || first_line.include?("phone") || first_line.include?("telefono") || first_line.include?("teléfono") || first_line.include?("status") || first_line.include?("estado")
    end
  end
end
