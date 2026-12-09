class Admin::InviteLinksController < AdminController
  # Replaces the invite link. The old one stops working; people who already
  # joined keep their access.
  def create
    current_account.reset_join_code
    redirect_to admin_users_path, notice: "New link made. The old one no longer works.", status: :see_other
  end
end
