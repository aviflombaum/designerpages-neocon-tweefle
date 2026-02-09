desc "seeds db"
task :seed => :environment do
  Rake::Task['seed:treatments'].invoke()
  Rake::Task['seed:sponsors'].invoke()
  Rake::Task['seed:settings'].invoke()
  Rake::Task['seed:people'].invoke()  
  Rake::Task['seed:tweets'].invoke()    
  Rake::Task['seed:raffles'].invoke()    
end