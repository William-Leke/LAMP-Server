# LAMP-Server

## Architecture Diagram

```mermaid
flowchart TB
	User((User)) -->|HTTP :80| IGW[Internet Gateway]
	User((User)) -->|SSH :22| IGW

	subgraph VPC["VPC 10.0.0.0/16"]
		IGW --- RT[Public Route Table]
		subgraph PublicSubnet["Public Subnet 10.0.1.0/24"]
			EC2["EC2 Instance\nAmazon Linux 2\nApache + PHP + MariaDB"]
		end
		RT --- PublicSubnet
		EC2 --- SG[Security Group\nAllow 80/22]
	end
```