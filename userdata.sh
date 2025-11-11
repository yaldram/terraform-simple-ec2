#!/bin/bash
# Update system packages
yum update -y

# Install nginx (Amazon Linux 2 uses amazon-linux-extras for latest nginx)
amazon-linux-extras install nginx1 -y

# Enable and start nginx
systemctl enable nginx
systemctl start nginx

# Write custom index.html
cat <<EOF > /usr/share/nginx/html/index.html
Hello from simple-ec2 - dev
EOF

# Set permissions
chown root:root /usr/share/nginx/html/index.html
chmod 0644 /usr/share/nginx/html/index.html
