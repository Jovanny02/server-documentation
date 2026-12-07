# info 
contains the nginx config used on the server


#commands
replace nginx conf file: cp -f /home/jovanny/DockerApps/Documentation/nginx/nginx.conf /etc/nginx/nginx.conf
Test your nginx config: sudo nginx -t
reload nginx: sudo systemctl reload nginx

sudo cp -f /home/jovanny/DockerApps/Documentation/nginx/nginx.conf /etc/nginx/nginx.conf && sudo nginx -t 
