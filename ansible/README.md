# Ansible Playbook — Patient Management Microservices

Ansible automation for deploying the Patient Management microservices to **AWS** (ECS Fargate) or **locally** (Docker Compose).

## Architecture

| Service | Port(s) | Dependencies |
|---|---|---|
| `api-gateway` | 4004 | Spring Cloud Gateway, JWT validation |
| `auth-service` | 4005 | PostgreSQL, Spring Security, JWT |
| `patient-service` | 4000 | PostgreSQL, Kafka, gRPC client |
| `analytics-service` | 4002 | Kafka consumer |
| `billing-service` | 4001, 9001 | gRPC server |

## Prerequisites

- Ansible ≥ 2.14
- Python 3.10+
- Docker Engine
- AWS CLI v2 (for AWS deployment)
- Required Ansible collections:
  ```bash
  ansible-galaxy collection install amazon.aws community.docker
  ```

## Quick Start

### AWS Deployment

1. Configure AWS credentials:
   ```bash
   export AWS_ACCESS_KEY_ID=your_key
   export AWS_SECRET_ACCESS_KEY=your_secret
   export AWS_ACCOUNT_ID=your_account_id
   export RDS_MASTER_PASSWORD=your_secure_password
   ```

2. Run the full deployment:
   ```bash
   ansible-playbook playbook.yml -i inventory/hosts.yml
   ```

3. Or run individual stages:
   ```bash
   # Provision infrastructure (VPC, RDS, MSK, ECS cluster, ALB)
   ansible-playbook playbook.yml -i inventory/hosts.yml --tags aws_infra

   # Build & push Docker images to ECR
   ansible-playbook playbook.yml -i inventory/hosts.yml --tags docker_build_push

   # Deploy ECS Fargate services
   ansible-playbook playbook.yml -i inventory/hosts.yml --tags aws_deploy
   ```

### Local Development

```bash
ansible-playbook playbook.yml -i inventory/hosts.yml --tags local_deploy
```

This starts PostgreSQL, Kafka, Zookeeper, and all microservices via Docker Compose.

## Configuration

All variables are in `group_vars/all.yml`:

| Variable | Description | Default |
|---|---|---|
| `aws_region` | AWS region | `us-east-1` |
| `rds_master_password` | RDS password | from `$RDS_MASTER_PASSWORD` |
| `jwt_secret` | JWT signing secret | base64 encoded string |
| `kafka_version` | MSK Kafka version | `2.8.0` |
| `ecs_task_cpu` | Fargate task CPU | `256` |
| `ecs_task_memory` | Fargate task memory (MiB) | `512` |

## Directory Structure

```
ansible/
├── playbook.yml                           # Main entry point
├── inventory/hosts.yml                    # Host inventory
├── group_vars/all.yml                     # Centralized variables
├── roles/
│   ├── prerequisites/tasks/main.yml       # Docker, AWS CLI, Python deps
│   ├── aws_infra/tasks/main.yml           # VPC, RDS, MSK, ECS, ALB
│   ├── docker_build_push/tasks/main.yml   # Build & push to ECR
│   ├── aws_deploy/                        # ECS task definitions & services
│   │   ├── tasks/main.yml
│   │   └── templates/task-definition.json.j2
│   └── local_deploy/                      # Docker Compose dev environment
│       ├── tasks/main.yml
│       ├── files/init-db.sh
│       └── templates/docker-compose.yml.j2
└── README.md
```
