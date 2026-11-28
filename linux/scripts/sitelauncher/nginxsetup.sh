#! /bin/bash
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source $DIR/decorators.sh
FILE="/var/settings/sites.json"

#Oddly enough, we don't actually update any nginx files here.
#The nginx machine monitors the sites.json for changes, and 
#then creates new confs, provisions ssls and sets up intital
#upstreams.

setupWPNGINX(){
    local -n cfg="$1"

    #slug = a-new-project |  a url safe string
    #lang = php | the language type for the project
    #tld = a-new-project.local | the url used for setting up the local site
    #framework = wordpress | if there is a framework used
    #type = singlesite | subtype for the framework
    #name = A New Project | a string identifier

    new_site=$(jq -n \
    --arg name "${cfg[name]}" \
    --arg directory "/var/www/${cfg[slug]}" \
    --arg tld "${cfg[tld]}" \
    --arg repo "" \
    --arg framework "${cfg[framework]}" \
    --arg type "${cfg[wpmu]}" \
    '{
        name: $name,
        directory: $directory,
        tld: $tld,
        repo: $repo,
        framework: $framework,
        type: $type
    }')
    

    jq --arg slug "${cfg[slug]}" --argjson site "$new_site" \
        '.sites[$slug] = $site' "$FILE" | sponge "$FILE"

}