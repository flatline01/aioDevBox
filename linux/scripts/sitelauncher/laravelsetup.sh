#! /bin/bash
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source $DIR/decorators.sh

#Oddly enough, we don't actually update any nginx files here.
#The nginx machine monitors the sites.json for changes, and 
#then creates new confs, provisions ssls and sets up intital
#upstreams.

setupLaravel(){
    local -n cfg="$1"

    #lang = php
    #tld = a-new-project.local
    #framework = wordpress
    #name = A New Project

}