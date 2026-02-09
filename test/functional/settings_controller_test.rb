require 'test_helper'

class SettingsControllerTest < ActionController::TestCase
  test "should get index" do
    get :index
    assert_response :success
    assert_not_nil assigns(:settings)
  end

  test "should get new" do
    get :new
    assert_response :success
  end

  test "should create settings" do
    assert_difference('Settings.count') do
      post :create, :settings => { }
    end

    assert_redirected_to settings_path(assigns(:settings))
  end

  test "should show settings" do
    get :show, :id => settings(:one).to_param
    assert_response :success
  end

  test "should get edit" do
    get :edit, :id => settings(:one).to_param
    assert_response :success
  end

  test "should update settings" do
    put :update, :id => settings(:one).to_param, :settings => { }
    assert_redirected_to settings_path(assigns(:settings))
  end

  test "should destroy settings" do
    assert_difference('Settings.count', -1) do
      delete :destroy, :id => settings(:one).to_param
    end

    assert_redirected_to settings_path
  end
end
