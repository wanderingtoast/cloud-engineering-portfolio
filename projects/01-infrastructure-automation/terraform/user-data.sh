#!/bin/bash
set -e

dnf install -y nginx

systemctl enable nginx
systemctl start nginx

cat > /usr/share/nginx/html/index.html <<'EOF'
<!DOCTYPE html>
<html>
<head>
    <title>Cloud Infrastructure Portfolio</title>
</head>
<body>
    <h1>Cloud Infrastructure Portfolio</h1>
    <p>Deployed using Terraform on AWS.</p>
    <p>Running on Amazon Linux 2023 with Nginx.</p>
</body>
</html>
EOF