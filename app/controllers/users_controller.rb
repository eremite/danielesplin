class UsersController < ApplicationController

  def index
    @users = User.order(created_at: :desc)
  end

  def new
    @user = User.new
  end

  def edit
    @user = find_user
  end

  def create
    @user = User.new(safe_params)
    if @user.save
      redirect_to :users, notice: 'User created.'
    else
      render :new, status: :unprocessable_content
    end
  end

  def update
    @user = find_user
    if @user.update(safe_params)
      respond_to do |format|
        format.html { redirect_to edit_user_url(@user), notice: 'Changes saved.' }
        format.json { render json: { user: @user }, status: :ok }
      end
    else
      respond_to do |format|
        format.html { render :edit, status: :unprocessable_content }
        format.json { render json: { errors: @user.errors.full_messages }, status: :unprocessable_content }
      end
    end
  end

  def destroy
    find_user.destroy
    redirect_to :users, notice: 'User deleted.'
  end

  private

  def find_user
    User.find(Current.user.parent? ? params.expect(:id) : Current.user.id)
  end

  def safe_params
    permitted_attributes = %i[name email color password password_confirmation]
    %i[role born_at].each do |field|
      permitted_attributes << field if Current.user.parent?
    end
    user_params = params.expect(user: [*permitted_attributes, { settings: {} }])
    user_params[:settings] = User.sanitize_settings(user_params[:settings]) if user_params[:settings].present?
    user_params
  end

  def authorized?
    return false if Current.user.nil?
    Current.user.parent? || Current.user.child?
  end

end
