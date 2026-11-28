import { input, select, confirm, password } from '@inquirer/prompts';
import { readFile } from 'node:fs/promises';
import { Chalk } from 'chalk';
import figlet from 'figlet';
import { Table } from 'console-table-printer';

const customChalk = new Chalk({level:3})
const p = new Table({
  columns: [
    { name: "key", title: "Key", alignment: "right" },
    { name: "value", title: "Value", alignment: "left" }
  ]
});

const sites = JSON.parse(await readFile('/var/settings/sites.json', 'utf8'));

const ctx = { output: process.stderr };   // keep stdout clean for the JSON
const a = {};

//custom validations
function checkSlug(str){
  if (Object.hasOwn(sites, str)) {
    return false;
  }
  return /^[a-z0-9-]+$/.test(str);
}
function checkBlank(str){
  return str.trim().length > 0
}

//using error here because bash captures stout
console.error(`
╔══════════════════════════════════════════════════════════╗
║               What do we want to build today?            ║
╚══════════════════════════════════════════════════════════╝`);
console.error(customChalk.italic.blackBright('Press Ctrl+C at any time to cancel.\n'));

a.name = (await input({
    message: 'Project name:',
    required: true,
    default: 'A New Project',
    prefix: '-',
    validate: (value) => checkBlank(value) || 'Cannot be only spaces.',
  }, ctx)).trim();

a.slug = (await input({
  message: 'Project Slug:',
  default: a.name.toLocaleLowerCase().split(" ").join("-"),
  validate: (v) => checkSlug(v) || 'Use lowercase letters, numbers and dashes. Cannot match an existing site slug.',
}, ctx)).trim();

a.framework = await select({
  message: 'Framework:',
  choices: [
    { name: 'WordPress', value: 'wordpress' },
    { name: 'Next.js',   value: 'nextjs' },
    { name: 'Laravel',   value: 'laravel' },
    { name: 'Node/Express',   value: 'node' },
    { name: 'Static/HTML',   value: 'static' },
    { name: 'Other',   value: 'other' },
  ],
}, ctx);

if(a.framework === "wordpress" || a.framework == "laravel"){
  a.lang = "php"
}


if(a.framework === "wordpress"){
  console.error(`
    Setting up a ${a.framework} instance. These values will be
    written into the wp_config, and will set the database 
    and .local urls. SSLs and nginx configs will be 
    automatically updated.   
    `)
  a.db_type = "mysql"
  a.wpmu = await select({
    message: 'Single or Multi Site:',
    choices: [
      { name: 'Single Site', value: 'singlesite' },
      { name: 'MultiSite',   value: 'multisite' },
    ],
  }, ctx);
  if(a.wpmu === "multisite"){
    a.wpmu = await select({
      message: 'Subdomain network or path?:',
      choices: [
        { name: 'Subdomain', value: 'subdomain' },
        { name: 'Path',   value: 'path' },
      ],
    }, ctx);
  }

  a.db_name = (await input({
    message: 'Database Name:',
    required: true,
    default: `wp_${a.slug.split("-").join("")}`,
    validate: (value) => checkBlank(value) || 'Cannot be only spaces.',
  }, ctx)).trim();

  

  a.local_db = (await confirm({
      message: 'Use local aioDevbox MySQL connection?',
    },
    { 
      output: process.stderr }
    )
  );

  if(a.local_db === true){
    console.error(customChalk.italic('Using default database setup.'));

    a.db_user = a.slug.split("-").join("");
    a.db_pass = process.env.MYSQL_PASSWORD;
    a.db_host = process.env.DB_CONNECTION;
    a.db_port = process.env.DB_PORT;
  }
  else{
    console.error(customChalk.italic('Use defaults for local set up, or add custom connections.'));
    a.db_user = (await input({
      message: 'Database User:',
      required: true,
      default: `${a.slug.split(" ").join("")}`,
      validate: (value) => checkBlank(value) || 'Cannot be only spaces.',
    }, ctx)).trim();
    a.db_pass =(await password({
      message:"Database Password",
      required:true,
      default:"changeme"
    }))
    a.db_host = (await input({
      message: 'Database host:',
      required: true,
      default: process.env.DB_CONNECTION,
      validate: (value) => checkBlank(value) || 'Cannot be only spaces.',
    }, ctx)).trim();
    a.db_port = (await input({
      message: 'Database port:',
      required: true,
      default: process.env.DB_PORT,
      validate: (value) => checkBlank(value) || 'Cannot be only spaces.',
    }, ctx)).trim();

  }
  


  a.tld = (await input({
    message: 'Site dev URL:',
    required: true,
    default: `${a.slug}.local`,
    validate: (value) => checkBlank(value) || 'Cannot be only spaces.',
  }, ctx)).trim();

   a.site_admin = (await input({
    message: 'Admin email:',
    required: true,
    default: `${process.env.SUPER_ADMIN}`,
    validate: (value) => checkBlank(value) || 'Cannot be only spaces.',
  }, ctx)).trim();
  
  a.site_admin_password = (await password({
    message:"Site Admin Password",
    validate: (value) => checkBlank(value) || 'Cannot be only spaces.',
    },
    { 
      output: process.stderr 
    }
  ))



}
console.error(`
╔══════════════════════════════════════════════════════════╗
║                    Site Setup Review                     ║
╚══════════════════════════════════════════════════════════╝`)
for(const [k,v] of Object.entries(a)){
  k.includes("pass") ? p.addRow({key:k,value:"*********"}) : p.addRow({key:k,value:v })
}
console.error(p.render() + "\n");


process.stdout.write(JSON.stringify(a));