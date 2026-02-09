require 'capistrano/ext/multistage'

require 'capistrano_colors'
require 'pp'
require "bundler/capistrano"

set :stages, %w(production)

set :user, 'deploy'

# output the time that this was started:
puts ""
puts "*" * 80
puts "  Started: #{Time.now}"
puts "*" * 80

set :application, 'tweefle'
set :deploy_to, "/home/#{user}/#{application}"
set :repository,          "git@github.com:designerpages/tweefle-neocon11"
set :scm,                 :git
set :deploy_via,          :remote_cache
set :copy_cache, true
set :copy_exclude, [".git"]
set :use_sudo, false

set :app_server, :passenger

# fixes a bug where servers screw up if there is a pty after being configured... not sure what's up.
default_run_options[:pty] = !exists?('no_pty')

# default ssh port
ssh_options[:port] = exists?('ssh_port') ? ssh_port : 22

# some paths and stuff
# remote paths:
set :rubyee_base, '/usr/local'

#========================
# Deploy Hooks
#========================

after 'deploy', 'deploy:restart'

# Should eventually move to deploy.rb but for now this only applies to development
namespace :deploy do
  task :default, :roles => [:app], :except => :gateway do
    transaction do
      update_code
      #web.disable
      symlink
    end
  end
  
  desc "set up the database.yml file into the shared directory"
  task :database_yml, :except => {:no_release => true} do
    db_yml_filepath = Capistrano::CLI.ui.ask("Path to database.yml file: ")
    db_yml_filepath = File.expand_path(db_yml_filepath)
    put File.read(db_yml_filepath), "database.yml"

		run "mv database.yml #{shared_path}/"
  end
  
  desc "symlink the database.yml shared file to the right place in the freshly deployed app"
  task :symlink_database_yml, :except => {:no_release => true} do
    run "ln -fs #{shared_path}/database.yml #{release_path}/config/database.yml"
  end
  
  task :restart, :roles => [:app] do
    run "touch #{release_path}/tmp/restart.txt"
  end
  
  desc "symlink the s3.yml shared file to the right place in the freshly deployed app"
  task :symlink_s3_yml, :except => {:no_release => true} do
    run "mkdir #{release_path}/config/credentials"
    #run "mkdir #{current_path}/tmp/pids"
    run "ln -fs #{shared_path}/s3.yml #{release_path}/config/credentials/s3.yml"
  end
  
  task :symlink_pid, :except => {:no_release => true} do
    run "ln -s #{shared_path}/pids #{release_path}/tmp"    
  end
    
  task :symlink_log, :except => {:no_release => true} do
    run "ln -s #{shared_path}/log #{release_path}"
  end
  
  task :build_assets, :roles => [:app], :except => {:no_release => true} do
    run_rake "asset:packager:build_all"
  end

  task :skeleton_directories, :except => {:no_release => true} do
    run "mkdir -p #{release_path}/tmp"
  end
    
  task :finalize_update, :roles => [:app], :except => {:no_release => true} do
    skeleton_directories
    symlink_log
    symlink_pid
    symlink_s3_yml
    symlink_database_yml
  end
  
  task :after_deploy, :except => {:no_release => true} do
    # delayed_job.stop
    # sphinx.stop
    # build_assets  
    # sphinx.symlink
    # sphinx.configure
    # sphinx.start
    # delayed_job.start    
  end
end

# add this to config/deploy.rb
namespace :delayed_job do
  desc "Start delayed_job process"
  task :start, :roles => :app, :only => {:delayed_job => true} do
    run "cd #{current_path}; script/delayed_job start -- #{rails_env}"
  end

  desc "Stop delayed_job process"
  task :stop, :roles => :app, :only => {:delayed_job => true} do
    run "cd #{current_path}; script/delayed_job stop -- #{rails_env}"
  end

  desc "Restart delayed_job process"
  task :restart, :roles => :app, :only => {:delayed_job => true} do
    delayed_job.stop
    delayed_job.start
  end
end

namespace :mongo do
  task :start, :roles => :app, :only => {:mongo => true} do
    run "sudo /usr/local/mongo/bin/mongod --fork --dbpath /usr/local/mongo/data --logpath /usr/local/mongo/log/mongod.log --logappend"
  end
end
  
namespace :sphinx do
  task :configure, :roles => [:app], :only => {:sphinx => true}, :except => {:no_release => true} do
    run_rake 'ts:conf'
  end
  
  task :start, :roles => [:app], :only => {:sphinx => true}, :except => {:no_release => true} do
    run_rake 'ts:start'
  end

  task :stop, :roles => [:app], :only => {:sphinx => true}, :except => {:no_release => true} do
    run_rake 'ts:stop'
  end

  task :index, :roles => [:app], :only => {:sphinx => true}, :except => {:no_release => true} do
    run_rake 'ts:in'
  end

  task :restart, :roles => [:app], :only => {:sphinx => true}, :except => {:no_release => true} do
    sphinx.stop
    sphinx.start
  end

  task :rebuild, :roles => [:app], :only => {:sphinx => true}, :except => {:no_release => true} do
    sphinx.stop
    sphinx.index
    sphinx.start
  end
  
  task :symlink, :roles => [:app], :only => {:sphinx => true}, :except => {:no_release => true} do
    run "ln -nfs #{shared_path}/db/sphinx #{release_path}/db/sphinx"
  end
end

def run_rake(*tasks)
  rails_env = fetch(:rails_env, "production")
  rake = fetch(:rake, "rake")  
  
  tasks.each do |t|
    run "if [ -d #{release_path} ]; then cd #{release_path}; else cd #{current_path}; fi; #{rake} #{t} RAILS_ENV=#{rails_env}"
  end
end

Dir[File.join(File.dirname(__FILE__), '..', 'vendor', 'gems', 'hoptoad_notifier-*')].each do |vendored_notifier|
  $: << File.join(vendored_notifier, 'lib')
end

require 'hoptoad_notifier/capistrano'