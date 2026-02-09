# namespace :db do
  namespace :seed do
    task :treatments => :environment do
      treatments = [
        {
          :name => "default"
        },
        {
          :name => "red"
        },
        {
          :name => "green"
        },
        {
          :name => "darkblue"
        },
        {
          :name => "orange"
        },
        {
          :name => "purple"
        },
        {
          :name => "brown"
        }
      ]
      Treatment.delete_all
      # ActiveRecord::Base.connection.execute("TRUNCATE TABLE treatments")
      Treatment.create(treatments)  
    end
  end
# end