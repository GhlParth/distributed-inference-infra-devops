# Distributed Inferencing Prototype - AWS Infrastructure

This repository contains the Infrastructure as Code (IaC) written in Terraform to deploy a highly secure, modular 3-tier distributed inferencing prototype on Amazon Web Services (AWS).

## 🏗 Architecture Diagram

*(Please place your architecture diagram image in the `screenshots` folder and ensure the name matches below)*

![Architecture Diagram](./screenshots/quickstart-architecture.png)

## 🌐 Infrastructure Overview

* **Networking:** Custom VPC with 1 Public Subnet (hosting the API Gateway and NAT Gateway) and 1 Private Subnet (hosting the workers).
* **Compute:**
  * **API Gateway (VM1):** Nginx reverse proxy exposed to the public internet.
  * **Caller Worker (VM2):** Node.js API worker running securely as a systemd service.
  * **Inference Worker (VM3):** Python engine communicating with the Caller Worker over an internal RPC websocket.
* **Network Hygiene:** The worker VMs (VM2 & VM3) are strictly isolated in a Private Subnet and have no public IP addresses. Outbound internet access for package installation is routed securely through the NAT Gateway. Strict Security Groups enforce that the workers are only accessible from the API Gateway.

---

## 🚀 Deployment Instructions

To redeploy this stack from scratch in a fresh AWS account, follow these steps:

### Prerequisites
* **AWS CLI:** Installed and configured with your credentials (`aws configure`).
* **Terraform:** Installed locally.

### Steps

1. **Clone this repository and navigate to the terraform directory:**
   ```bash
   git clone <repository_url>
   cd terraform/
   ```

2. **Initialize Terraform:**
   This will download the required AWS plugins and initialize the remote backend.
   ```bash
   terraform init
   ```

3. **Preview the infrastructure changes:**
   ```bash
   terraform plan
   ```

4. **Deploy the infrastructure:**
   Terraform will automatically generate and save an SSH key locally.
   ```bash
   terraform apply -auto-approve
   ```

---

## 🧪 API Testing (Proof of Work)

Once the deployment finishes, Terraform will output the `api_gateway_public_ip`. Wait approximately 2-3 minutes for the EC2 `user_data` scripts to finish installing Node.js and Python.

Execute the following `curl` command to hit the JSON API:

**Sample Request:**
```bash
curl -s http://<API_GATEWAY_PUBLIC_IP>/v1/chat/completions
```

**Sample Response:**
```json
{
  "status": "ok", 
  "worker": "vm2"
}
```
*(This confirms the public internet successfully hit the Nginx reverse proxy, which routed traffic across the private subnet to the Node.js backend.)*

### Execution Proof
*(Please place a screenshot of your successful terminal/API test in the `screenshots` folder)*

![API Test Proof](./screenshots/api_test_proof.png)

---

## 🛠 My Implementation Journey & Error Handling

### 1. Planning & Architecture Design
First, I thoroughly read the documentation to understand the architecture requirements. To visualize the workflow, I used **eraser.io** to map out the infrastructure, redrawing the diagram three times to ensure I completely understood the network flow and isolation requirements.

### 2. Manual Proof of Concept
Before writing any Terraform code, I built the entire infrastructure manually using the AWS Console to validate the design:
* **Networking:** Created the VPC -> Subnets -> Route Tables -> Associated Route Tables to Subnets. Created a NAT Gateway in the Public Subnet and an Internet Gateway (IGW).
* **Compute:** Spun up three EC2 instances. 
  * VM1 in the Public Subnet with a public IP.
  * VM2 and VM3 in the Private Subnet with only private IPs.
* **Security:** Configured Security Groups so VM2 and VM3 were only accessible via VM1.
* **Configuration:** Wrote the initial setup scripts for all three VMs to establish the distributed system.

### 3. Challenges & Error Handling
During the manual deployment, I faced an issue where the instances started running, but the setup scripts placed in the **EC2 User Data** did not execute as expected. 
* **Resolution:** I manually SSH'd into the servers, created the setup scripts directly on the machines, and ran them to successfully start the application. After proving the manual setup worked, I integrated these working scripts back into the final Terraform code.

### 4. Infrastructure as Code (IaC)
Once the manual deployment was proven successful, I translated the entire architecture into the modular Terraform code found in this repository.

---

## 🔮 Production Deployment

### What I would apply or harden before putting this in production
If this architecture were moving to a real, public-facing production environment, I would implement the following security and reliability enhancements:

1. **HTTPS/SSL Encryption:** I would replace the raw Nginx EC2 instance with an Application Load Balancer (ALB) and attach an AWS ACM SSL Certificate to ensure all internet traffic is encrypted. Nginx would then sit behind the ALB.
2. **Remove SSH Port 22 Open to the World:** Currently, the API Gateway allows SSH from `0.0.0.0/0`. In production, I would remove Port 22 access entirely and rely on AWS Systems Manager (SSM) Session Manager for secure, keyless terminal access. Also there is another solution is that if we want to use the SSH then give access for SSH with particular IP address or particular IP address range.
3. **IAM Instance Profiles:** Instead of relying on hardcoded keys or broad permissions, I would attach strict IAM roles to the EC2 instances, adhering to the principle of least privilege.
4. **WAF (Web Application Firewall):** Attach AWS WAF to the API Gateway to block malicious traffic, SQL injection, and DDoS attempts.

### What I would do differently if the AI model were 100x larger
Scaling an AI inference model by 100x requires a fundamental shift from a synchronous architecture to an asynchronous, distributed queue architecture.

1. **Asynchronous Queues:** I would replace the persistent WebSocket RPC connection between the Caller Worker and the Inference Worker with an enterprise message broker like Amazon SQS, RabbitMQ, or Apache Kafka. The Caller Worker would push jobs to the queue and return a `job_id` to the user immediately, rather than blocking the HTTP request while the massive model computes.
2. **GPU Compute & Orchestration:** A 100x larger model cannot run on standard EC2 instances. I would transition the Inference Workers to GPU-optimized instances (like AWS `p4d` or `g5` series). To manage them efficiently, I would containerize the workers and use Amazon EKS (Kubernetes) to orchestrate them.
3. **Dynamic Auto-Scaling (ASG):** I would wrap the Inference Workers in an Auto Scaling Group triggered by the depth of the SQS queue. If the queue backs up, AWS automatically spins up more GPU instances to handle the load.
4. **Model Storage:** Massive models take a long time to load. I would bake the model weights directly into a custom Amazon Machine Image (AMI) or mount them dynamically using Amazon EFS to drastically reduce container startup times during scaling events.

---

## 📸 AWS Infrastructure Proof

Here are the screenshots confirming the successful creation of the AWS resources:

### Custom VPC Setup
![VPC Dashboard](./screenshots/vpc.png)

### EC2 Servers
![EC2 Instances](./screenshots/server.png)

### Terraform Resource List
![Terraform Resources](./screenshots/resource_list.png)


## 🤝 Let’s Connect

If you're a recruiter, engineer, or cloud enthusiast interested in DevOps and automation, feel free to connect with me.

- 💼 **[LinkedIn](www.linkedin.com/in/gohel-parth-a73625212)**
- 📧 **[Email](parthngohel004@gmail.com)**



## 👤 Author

**Parth Gohil**  
- [@Parth Gohel](https://github.com/GhlParth)
DevOps Engineer | Cloud | Automation