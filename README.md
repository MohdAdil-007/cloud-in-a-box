# Cloud-in-a-Box: Automated AWS Infrastructure Provisioning & Telemetry Dashboard

End-to-end **Infrastructure as Code (IaC)** and **agentless Configuration Management** pipeline using **Terraform** and **Ansible** on **AWS (`ap-south-1`)**.

Instead of manual AWS Console provisioning ("ClickOps") and ad-hoc SSH setup, Terraform provisions the EC2 server, Security Group, and SSH key pair, automatically generates Ansible's dynamic inventory, and hands off to an idempotent Ansible playbook that installs Nginx + `cronie`, schedules a persistent 1-minute uptime logger, and renders a live Jinja2 telemetry dashboard with an interactive SRE Incident Response mini-game.

---

## Architecture & Workflow

```text
[ Control Node (Linux VM / Local) ]
   │
   ├── 1. Terraform (init -> plan -> apply)
   │      ├── Queries latest Amazon Linux 2023 AMI (ap-south-1)
   │      ├── Registers ed25519 SSH Key Pair & Security Group (TCP 22, 80)
   │      ├── Provisions t3.micro EC2 Instance (INT333-Cloud-In-A-Box)
   │      └── Auto-generates ansible/inventory.ini via local_file
   │
   └── 2. Ansible (ansible-playbook playbook.yml)
          ├── Connects agentlessly over SSH (ec2-user + ed25519)
          ├── Installs & enables nginx and cronie (systemd)
          ├── Configures persistent 1-minute cron -> /usr/share/nginx/html/uptime.txt
          └── Renders templates/index.html.j2 with live Ansible system facts
                 │
                 ▼
      [ Live Browser Dashboard: http://<EC2-PUBLIC-IP> ]
```

---

## Repository Structure

```text
cloud-in-a-box/
├── .gitignore
├── README.md
├── terraform/
│   ├── main.tf                  # AWS provider, AL2023 AMI data source, Key Pair, SG, EC2, local_file inventory
│   └── outputs.tf               # Exports instance_public_ip and website_url
└── ansible/
    ├── ansible.cfg              # Points to ./inventory.ini and disables interactive host key checking
    ├── playbook.yml             # Idempotent setup for nginx, cronie, cron logger, and dashboard template
    └── templates/
        └── index.html.j2        # Dynamic HTML/CSS/JS dashboard + SRE Incident Response reflex mini-game
```

> **Note:** `ansible/inventory.ini`, `.terraform/`, `*.tfstate*`, and SSH private keys are intentionally excluded via `.gitignore` so no live IPs, state secrets, or credentials are committed.

---

## Tools & Technologies

| Tool / Service | Role |
| :--- | :--- |
| **Terraform** | Declarative AWS provisioning (`aws_key_pair`, `aws_security_group`, `aws_instance`, `local_file`) |
| **Ansible** | Agentless SSH configuration management, package/service setup, cron, and handlers |
| **AWS EC2 (Amazon Linux 2023)** | Target compute instance (`t3.micro` in `ap-south-1`) |
| **Nginx & Cronie** | HTTP web server and persistent 1-minute uptime telemetry scheduler |
| **Jinja2** | Injects live Ansible facts (`hostname`, OS, private IP, vCPU, RAM) into the dashboard |

---

## Quickstart

### Prerequisites
- [Terraform](https://developer.hashicorp.com/terraform/downloads) (`>= 1.5.0`)
- [Ansible](https://docs.ansible.com/) (`ansible-core` on a Linux control node or WSL)
- [AWS CLI v2](https://aws.amazon.com/cli/) configured (`aws configure` with region `ap-south-1`)
- An SSH key pair at `~/.ssh/id_ed25519` and `~/.ssh/id_ed25519.pub`

### 1. Provision AWS Infrastructure
```bash
cd terraform
terraform init
terraform plan
terraform apply -auto-approve
```
Terraform outputs `instance_public_ip` and `website_url` and automatically writes `../ansible/inventory.ini`.

### 2. Verify Connectivity & Deploy Dashboard
Wait ~20–30 seconds for EC2 `cloud-init` to finish booting, then run:
```bash
cd ../ansible
ansible all -m ping
ansible-playbook playbook.yml
```

### 3. Verify Idempotency
Re-run the playbook immediately to confirm zero redundant changes (`changed=0`):
```bash
ansible-playbook playbook.yml
```

### 4. Open the Live Dashboard
Open the `website_url` printed by Terraform (`http://<EC2-PUBLIC-IP>`) in your browser to view:
- Live EC2 hostname, OS version, private IP, vCPU, and memory facts
- Auto-refreshing `/uptime.txt` cron telemetry log
- Interactive **SRE Incident Response Mini-Game** (reaction-time reflex drill)

### 5. Clean Teardown
Destroy all provisioned AWS resources when finished to avoid charges:
```bash
cd ../terraform
terraform destroy -auto-approve
```

---

## Author

- **Mohammed Adil** — B.Tech CSE (Cloud Computing), Course **INT333: DevOps Advance Configuration Management**
