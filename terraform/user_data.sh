#!/bin/bash
# 1. Cập nhật và cài đặt Docker
sudo apt-get update
sudo apt-get install -y docker.io docker-compose awscli

# 2. Khởi động Docker
sudo systemctl start docker
sudo systemctl enable docker

# 3. Tạo thư mục dữ liệu
sudo mkdir -p /var/lib/sql_data
sudo chown -R 10001:10001 /var/lib/sql_data 

# 4. Tạo file docker-compose tại Cloud
cat <<EOF > /home/ubuntu/docker-compose.yml
version: '3.8'
services:
  sqlserver:
    image: mcr.microsoft.com/mssql/server:2022-latest
    container_name: sqlserver
    restart: always
    environment:
      ACCEPT_EULA: "Y"
      MSSQL_SA_PASSWORD: "Anh@12345"
    ports:
      - "1433:1433"
    volumes:
      - /var/lib/sql_data:/var/opt/mssql
    networks:
      - migration-net

  webdt3:
    image: vuanh2004/webdt3:final
    container_name: webdt3
    restart: always
    depends_on:
      - sqlserver
    environment:
      ConnectionStrings__DefaultConnection: "Server=sqlserver;Database=QLTH;User Id=sa;Password=Anh@12345;TrustServerCertificate=True;Encrypt=False"
    ports:
      - "80:5254"
    networks:
      - migration-net

networks:
  migration-net:
    driver: bridge
EOF

# 5. Chạy hệ thống
sudo docker-compose -f /home/ubuntu/docker-compose.yml up -d

# 6. MIGRATION: Đợi SQL Server khởi động và Restore dữ liệu từ S3
echo "Waiting for SQL Server to start..."
sleep 30 
sudo aws s3 cp s3://backupdb/QLTH.bak /tmp/QLTH.bak
sudo docker exec sqlserver /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P 'Anh@12345' -C -Q "RESTORE DATABASE [QLTH] FROM DISK='/tmp/QLTH.bak' WITH REPLACE"