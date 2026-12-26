variable "mykey" {
  description = "Name of an existing EC2 key pair, without .pem"
}

variable "allowed_cidr" {
  description = "Your own IP range for SSH and the Jenkins UI, for example 203.0.113.10/32"
}

variable "backend" {
  default     = "jenkins-project-backend"
  description = "Unique name of the S3 bucket for the Terraform state, must match solution-files/main.tf"
}

variable "instancetype" {
  default = "t3a.medium"
}

variable "tag" {
  default = "Jenkins_Server"
}

variable "jenkins-sg" {
  default = "jenkins-server-sec-gr-208"
}
