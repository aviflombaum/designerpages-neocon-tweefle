# namespace :db do
  namespace :seed do
    task :sponsors => :environment do
      treatments = Treatment.find(:all)
      sponsors = [
        {
          :name => "Designer Pages",
          :twitter_user_ids => "4069488,2085091,12764282",
          :twitter_user_names => "designerpages,aviflombaum,jls244",
          :treatment_ids => treatments.detect{|t| t.name == "red"}.id,
          :avatar => "designerpages"
        },
        {
          :name => "Archinect",
          :twitter_user_names => "archinect",
          :twitter_user_ids => "14289603",
          :treatment_ids => treatments.detect{|t| t.name == "darkblue"}.id,
          :avatar => "archinect"
        },
        {
          :name => "Design Milk",
          :twitter_user_names => "designmilk",
          :twitter_user_ids => "15446126",
          :treatment_ids => treatments.detect{|t| t.name == "brown"}.id,
          :avatar => "designmilk"
        },
        {
          :name => "The Mohawk Group",
          :twitter_user_names => "themohawkgroup",
          :twitter_user_ids => "24738508",
          :treatment_ids => "0",
          :avatar => "themohawkgroup"
        },
        {
          :name => "Allsteel",
          :twitter_user_names => "allsteel",
          :twitter_user_ids => "21725200",
          :treatment_ids => "0",
          :avatar => "allsteel"
        }      ]
      Sponsor.delete_all
      # ActiveRecord::Base.connection.execute("TRUNCATE TABLE sponsors")
      Sponsor.create(sponsors)  
    end
  end
# end