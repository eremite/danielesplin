class PostsController < ApplicationController

  def index
    redirect_to Post.at_desc.first
  end

  def show
    @post = Post.find(params.expect(:id))
  end

  def new
    @post = Post.new(safe_params).with_defaults
  end

  def edit
    @post = Post.find(params.expect(:id))
  end

  def create
    @post = Post.new(safe_params)
    if @post.save
      redirect_to :posts, notice: 'Blog Post saved.'
    else
      render :new, status: :unprocessable_content
    end
  end

  def update
    @post = Post.find(params.expect(:id))
    if @post.update(safe_params)
      redirect_to :posts, notice: 'Post saved.'
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    @post = Post.find(params.expect(:id))
    @post.destroy
    redirect_to :posts, notice: 'Post destroyed.'
  end

  private

  def safe_params
    params.permit(post: %i[at title body post_tag_list])[:post]
  end

  def authorized?
    return true if Current.user.present?
    user = User.where.not(access_token: [nil, '']).find_by!(access_token: params.expect(:access_token))
    return false if action_name != 'show' || user.access_token_expires_at.past?
    user.log('blog')
    true
  end

end
