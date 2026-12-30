locals {
  bastion_pubkey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKW6DY01tFtWJkDjLjI8gVnOC83Ty00sBguylwyIKTpS ubuntu@bastion-01"
}

resource "aws_security_group" "private_nodes_ssh" {
  name        = "linux2-v2-private-nodes-ssh"
  description = "Allow SSH from bastion VPC/IP and local IP"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["82.131.117.67/32", aws_instance.bastion.private_ip != "" ? "${aws_instance.bastion.private_ip}/32" : "82.131.117.67/32"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_instance" "app" {
  ami                    = data.aws_ami.ubuntu_2404.id
  instance_type          = "t3.micro"
  subnet_id              = aws_instance.bastion.subnet_id
  key_name               = aws_instance.bastion.key_name
  vpc_security_group_ids = [aws_security_group.private_nodes_ssh.id]
  user_data_replace_on_change = true

  user_data = <<-EOF
    #!/bin/bash
    mkdir -p /home/ubuntu/.ssh
    echo "${local.bastion_pubkey}" >> /home/ubuntu/.ssh/authorized_keys
    chown -R ubuntu:ubuntu /home/ubuntu/.ssh
    chmod 700 /home/ubuntu/.ssh
    chmod 600 /home/ubuntu/.ssh/authorized_keys
  EOF

  tags = {
    Name = "linux2-v2-app-01"
  }
}

resource "aws_instance" "db" {
  ami                    = data.aws_ami.ubuntu_2404.id
  instance_type          = "t3.micro"
  subnet_id              = aws_instance.bastion.subnet_id
  key_name               = aws_instance.bastion.key_name
  vpc_security_group_ids = [aws_security_group.private_nodes_ssh.id]
  user_data_replace_on_change = true

  user_data = <<-EOF
    #!/bin/bash
    mkdir -p /home/ubuntu/.ssh
    echo "${local.bastion_pubkey}" >> /home/ubuntu/.ssh/authorized_keys
    chown -R ubuntu:ubuntu /home/ubuntu/.ssh
    chmod 700 /home/ubuntu/.ssh
    chmod 600 /home/ubuntu/.ssh/authorized_keys
  EOF

  tags = {
    Name = "linux2-v2-db-01"
  }
}

resource "aws_instance" "logs" {
  ami                    = data.aws_ami.ubuntu_2404.id
  instance_type          = "t3.micro"
  subnet_id              = aws_instance.bastion.subnet_id
  key_name               = aws_instance.bastion.key_name
  vpc_security_group_ids = [aws_security_group.private_nodes_ssh.id]
  user_data_replace_on_change = true

  user_data = <<-EOF
    #!/bin/bash
    mkdir -p /home/ubuntu/.ssh
    echo "${local.bastion_pubkey}" >> /home/ubuntu/.ssh/authorized_keys
    chown -R ubuntu:ubuntu /home/ubuntu/.ssh
    chmod 700 /home/ubuntu/.ssh
    chmod 600 /home/ubuntu/.ssh/authorized_keys
  EOF

  tags = {
    Name = "linux2-v2-logs-01"
  }
}

output "node_private_ips" {
  value = {
    app  = aws_instance.app.private_ip
    db   = aws_instance.db.private_ip
    logs = aws_instance.logs.private_ip
  }
}
