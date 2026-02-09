class SiteController < ApplicationController
  def index
    @leaders = Person.find_leaders
  end
end
