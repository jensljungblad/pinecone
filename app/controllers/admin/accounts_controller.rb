class Admin::AccountsController < AdminController
  before_action :set_account

  def edit
  end

  def update
    respond_to do |format|
      if @account.update(account_params)
        format.html { redirect_to edit_admin_account_path, notice: "Settings were successfully updated.", status: :see_other }
      else
        format.html { render :edit, status: :unprocessable_entity }
      end
    end
  end

  private

  def set_account
    @account = current_account
  end

  def account_params
    params.expect(account: [ :enable_comments, :enable_reactions ])
  end
end
