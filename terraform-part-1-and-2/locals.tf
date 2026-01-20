locals {
  user_data = base64encode(<<-EOF
    #!/bin/bash
    yum update -y
    yum install -y nginx
    systemctl start nginx
    systemctl enable nginx
    echo "<h1> HELLO WORDLD TRUBIT </h1>" > /usr/share/nginx/html/index.html
  EOF
  )
}
