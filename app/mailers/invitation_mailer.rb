class InvitationMailer < ApplicationMailer
  def team_invite
    @invitation = params[:invitation]
    @organization = @invitation.organization
    mail(to: @invitation.email, subject: "Te invitaron a unirte a #{@organization.name}")
  end
end
