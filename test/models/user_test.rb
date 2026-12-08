require 'test_helper'

class UserTest < ActiveSupport::TestCase

  test 'valid' do
    assert users(:base).valid?
  end

  test 'sanitize_settings normalizes nested ActionController::Parameters and arrays to plain hashes with string keys' do
    params = ActionController::Parameters.new(
      replacements: ActionController::Parameters.new(brb: 'be right back'),
      tags: [ActionController::Parameters.new(name: 'work'), 'personal']
    )
    result = User.sanitize_settings(params)
    assert_instance_of Hash, result
    assert_instance_of Hash, result['replacements']
    assert_equal({ 'brb' => 'be right back' }, result['replacements'])
    assert_equal([{ 'name' => 'work' }, 'personal'], result['tags'])
  end

  test 'sanitize_settings converts plain hashes with symbol keys to string keys' do
    result = User.sanitize_settings(theme: 'dark', replacements: { omw: 'on my way' })
    assert_equal({ 'theme' => 'dark', 'replacements' => { 'omw' => 'on my way' } }, result)
  end

  test 'sanitize_settings returns an empty hash for non-hash non-parameter inputs' do
    assert_equal({}, User.sanitize_settings(nil))
    assert_equal({}, User.sanitize_settings('invalid'))
    assert_equal({}, User.sanitize_settings(123))
  end

  test 'log' do
    user = users(:base)
    user.log_entries.destroy_all
    assert user.log('blog')
    assert user.log_entries.present?
    assert_not_nil user.viewed_blog_at
  end

  test 'father?' do
    assert_not User.new(role: 'mother').father?
    assert User.new(role: 'father').father?
  end

  test 'mother?' do
    assert_not User.new(role: 'father').mother?
    assert User.new(role: 'mother').mother?
  end

  test 'guest?' do
    assert_not User.new(role: 'father').guest?
    assert User.new(role: 'guest').guest?
  end

  test 'users_whose_entries_i_can_edit' do
    guest = users(:base)
    child = users(:child)
    parent = users(:admin)
    assert guest.users_whose_entries_i_can_edit.empty?
    assert parent.users_whose_entries_i_can_edit.include?(parent)
    assert parent.users_whose_entries_i_can_edit.include?(child)
  end

  test 'grant_access' do
    user = User.new
    user.grant_access
    assert_not_nil user.access_token
    assert_not_nil user.access_token_expires_at
  end

  test 'grant_access!' do
    user = users(:base).tap { |u| u.update_columns(access_token: nil, access_token_expires_at: nil) }
    user.grant_access!
    assert_not_nil user.reload.access_token
    assert_not_nil user.access_token_expires_at
  end

  test 'contrast_color' do
    assert_equal '#000000', User.new(color: nil).contrast_color
    assert_equal '#ffffff', User.new(color: '#111111').contrast_color
    assert_equal '#000000', User.new(color: '#eeeeee').contrast_color
  end

  test 'replacements' do
    user = User.new(settings: { replacements: { 'hi' => 'hello' } })
    assert_equal 'hello', user.replacements['hi']
  end

end
