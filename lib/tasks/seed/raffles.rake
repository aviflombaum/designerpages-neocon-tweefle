namespace :seed do
  task :raffles => :environment do
    raffles = [
      {
       :name => "Monday Morning",
       :start_time => '2009-06-15 13:30:00', # UTC of Monday, June 15th, 8:30am Chicago Time 
       :end_time => '2009-06-15 17:30:00', # UTC of Monday, June 15th, 12:30pm Chicago Time 
       :prize => "Nano"
      },
      {
       :name => "Monday Afternoon",
       :start_time => '2009-06-15 17:30:00', # UTC of Monday, June 15th, 12:30pm Chicago Time 
       :end_time => '2009-06-15 21:30:00', # UTC of Monday, June 15th, 4:30pm Chicago Time 
       :prize => "Nano"
      },
      {
       :name => "Tuesday Morning",
       :start_time => '2009-06-16 13:30:00', # UTC of Tuesday, June 16th, 8:30am Chicago Time 
       :end_time => '2009-06-16 17:30:00', # UTC of Tuesday, June 16th, 12:30pm Chicago Time 
       :prize => "Nano"
      },
      {
       :name => "Tuesday Afternoon",
       :start_time => '2009-06-16 17:30:00', # UTC of Tuesday, June 16th, 12:30pm Chicago Time 
       :end_time => '2009-06-16 21:30:00', # UTC of Tuesday, June 16th, 4:30pm Chicago Time 
       :prize => "Nano"
      },
      {
       :name => "Wednesday Morning",
       :start_time => '2009-06-17 13:30:00', # UTC of Wednesday, June 17th, 8:30am Chicago Time 
       :end_time => '2009-06-17 17:30:00', # UTC of Wednesday, June 17th, 12:30pm Chicago Time 
       :prize => "Nano"
      },
      {
       :name => "Wendesday Afternoon",
       :start_time => '2009-06-17 17:30:00', # UTC of Wednesday, June 17th, 12:30pm Chicago Time 
       :end_time => '2009-06-17 21:30:00', # UTC of Wednesday, June 17th, 4:30pm Chicago Time 
       :prize => "Nano"
      }
    ]
    Raffle.delete_all
    Raffle.create(raffles)
  end
end