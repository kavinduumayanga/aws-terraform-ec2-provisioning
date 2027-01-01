#!/bin/bash

set -e

# Install Apache web server
dnf install -y httpd

# Deploy the website
cat > /var/www/html/index.html <<'EOF'
<!DOCTYPE html>
<html>
<head>
    <title>TerraOps</title>
</head>
<body>
    <h1>Welcome to TerraOps</h1>
    <h2>Infrastructure Deployed Successfully!</h2>
    <p>Provisioned using Terraform on AWS EC2.</p>
    <p>Web server configured using Bash automation.</p>
</body>
</html>
EOF

# Start Apache web server
systemctl start httpd

# Enable Apache on system boot
systemctl enable httpd

# Verify Apache service
systemctl is-active httpd