puts "USER: #{user}"

# The Doors of Durin; Speak friend and enter.
set :gateway, "gateway.example.com"

set :branch, 'master'
set :rails_env, 'production'

# In order to connect to these servers through the gateway,
# you MUST use the FQDN of the internal interface AND specify
# the ssh port in the hostnames below.
#
# ie: some-host.int.example.com:22

role :gateway, "#{gateway}:22", :no_release => true

# roles:
role :app, "app001.int.example.com:22"

role :db, "mysql001.int.example.com:22", :primary => true, :server_id => 1, :no_release => true
role :db, "mysql002.int.example.com:22", :server_id => 2, :no_release => true
role :db, "mysql-dr100.int.example.com:22", :server_id => 100, :no_release => true
# role :db, "mysql-ro200.int.example.com:22", :server_id => 200

role :web, "balancer01.int.example.com:22", :no_release => true
role :web, "balancer02.int.example.com:22", :no_release => true
role :web, "balancer03.int.example.com:22", :no_release => true
