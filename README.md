# Jenkins pipeline for a three-tier app on AWS

A Jenkins pipeline that creates servers with Terraform, builds three container images, pushes them to Amazon ECR and deploys them with Ansible.

The todo application (React, Node.js, PostgreSQL) was written by [Clarusway](https://clarusway.com) developers and is used here as sample code. My part is the DevOps side: the pipeline, Terraform, Ansible, the container images and the network rules.

```mermaid
flowchart LR
  subgraph Jenkins server
    tf[Terraform] --> build[Docker build] --> push[Push to ECR] --> ans[Ansible]
  end
  user([Browser]) -->|3000| react[React on Nginx]
  react -->|5000| node[Node.js API]
  node -->|5432| db[(PostgreSQL)]
  ans -.->|SSH| react & node & db
```

![Todo page](todo_web.png)

## What is inside

| Path | Content |
| --- | --- |
| `jenkins_server/` | Terraform for the Jenkins server, its IAM role and the S3 bucket for Terraform state |
| `solution-files/Jenkinsfile` | The pipeline. If it fails, it removes what it created |
| `solution-files/main.tf` | Three EC2 instances and their security group |
| `solution-files/docker-project.yml` | Ansible playbook: installs Docker and starts one container per server |
| `for_devops_files/` | Application code, Dockerfiles, Ansible config and dynamic inventory |
| `compose.yaml` | Runs the same three containers locally |

## Run the app locally

```bash
export DB_PASSWORD="$(openssl rand -hex 16)"
docker compose up -d --build
```

Open http://127.0.0.1:3000. Stop and delete everything with `docker compose down -v`. `podman-compose` works too.

## Run the pipeline on AWS

This creates paid resources.

1. In `jenkins_server/`, run `terraform init` and `terraform apply`. It asks for your key pair name and your own IP range. If you change the state bucket name, use the same name in `solution-files/main.tf`.
2. Create the database password as an SSM SecureString parameter named `db_password`.
3. In Jenkins, install the Ansible, Terraform and Slack plugins. Define tools named `ansible` and `terraform`, an SSH credential named `project-208` and a Slack token named `jenkins-slack`.
4. Create a pipeline job from this repository with script path `solution-files/Jenkinsfile`, and run it with the `ALLOWED_CIDR` parameter.

## Security choices

- The database password comes from SSM at deploy time. It is not in Git, in the images or in the build log.
- Only port 3000 is reachable from outside, and only from the range you give. The API and the database accept traffic only from the app servers, and SSH only from the Jenkins server.
- The API and web containers do not run as root.

## Limits

- Checked in December 2026: the app was tested in local containers, Terraform passed `validate`, the playbook passed a syntax check and the Jenkinsfile passed the Jenkins linter.
- The AWS part ran in the first version. It was **not run again** after these changes, to avoid cost. Check the AMI ID in `main.tf` before you use it.
- The Jenkins server role has broad AWS permissions, because the pipeline creates IAM roles and servers. Narrow it for real use.
- The app has no login and no HTTPS.
