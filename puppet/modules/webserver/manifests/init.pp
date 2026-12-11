class webserver (
  String $site_title = 'INT333 Automated Web Server',
) {
  package { 'nginx': ensure => installed }

  file { '/var/www/html/index.html':
    ensure  => file,
    content => epp('webserver/index.html.epp', { 'title' => $site_title }),
    require => Package['nginx'],
    notify  => Service['nginx'],
  }

  file { '/etc/nginx/sites-available/default':
    ensure  => file,
    content => @(END),
      server {
          listen 80 default_server;
          root /var/www/jobtracker;
          index index.html;

          location / {
              try_files $uri $uri/ /index.html;
          }

          location /api/ {
              proxy_pass http://127.0.0.1:8080/api/;
              proxy_set_header Host $host;
              proxy_set_header X-Real-IP $remote_addr;
          }
      }
      | END
    require => Package['nginx'],
    notify  => Service['nginx'],
  }

  service { 'nginx':
    ensure => running,
    enable => true,
  }
}
