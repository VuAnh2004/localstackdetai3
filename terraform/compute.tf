# 1. Khai báo máy chủ ảo (EC2 Instance) đại diện cho Server ứng dụng
resource "aws_instance" "web_server" {
  ami           = "ami-0c55b159cbfafe1f0" # AMI giả lập của LocalStack
  instance_type = "t3.micro"
  
  # Kết nối vào Subnet đã tạo trong network.tf
  subnet_id                   = aws_subnet.public_subnet.id
  vpc_security_group_ids      = [aws_security_group.web_sg.id]
  associate_public_ip_address = true

  # Cấu hình IAM để server có quyền ghi log vào CloudWatch
  iam_instance_profile = aws_iam_instance_profile.ec2_profile.name

  # Script "di chuyển" và cài đặt ứng dụng (User Data)
  user_data = <<-EOF
              #!/bin/bash
              # Cập nhật hệ thống
              yum update -y
              # Cài đặt Docker để chạy ứng dụng y hệt dưới Local
              yum install -y docker
              service docker start
              usermod -a -G docker ec2-user
              
              # Pull và chạy ứng dụng từ Docker Hub
              docker run -d -p 80:5254 --name webdt3 vuanh2004/webdt3:final
              EOF

  tags = {
    Name = "Web-App-Migration-Server"
  }
}

# 2. Khai báo Profile để gán Role cho EC2
resource "aws_iam_instance_profile" "ec2_profile" {
  name = "web-ec2-profile"
  role = aws_iam_role.ec2_role.name
}

# 3. Output để bạn lấy IP truy cập sau khi "Bê" lên Cloud
output "instance_public_ip" {
  value       = aws_instance.web_server.public_ip
  description = "Địa chỉ IP truy cập ứng dụng trên Cloud"
}