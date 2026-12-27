#!/bin/bash
# Retry because the network can blink while the Elastic IP is attached
until dnf install -y nginx; do
  sleep 10
done

cat > /usr/share/nginx/html/index.html <<'HTML'
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Project-03</title>
  <style>
    body { font-family: sans-serif; text-align: center; padding: 60px 20px;
           background: #0f172a; color: #f8fafc; }
    h1 { color: #38bdf8; }
  </style>
</head>
<body>
  <h1>Project-03 is live</h1>
  <p>AWS infrastructure built with Terraform and GitHub Actions.</p>
  <p>Environment: ${environment}</p>
</body>
</html>
HTML

systemctl enable --now nginx
