Business Case: Deploying a Simple Web Application Infrastructure
Scenario:
A small business wants to deploy a basic web application for internal use. They require secure, scalable, and cost-effective infrastructure using Azure. The business needs the following:

A private network for security.

A virtual machine (VM) to host the application.
ex
Storage for application files and logs.

Isolation of resources for future scalability.

Requirements
Virtual Network (VNet)

    A new VNet with one or two subnets (e.g., one for app servers, one reserved for databases).

Virtual Machine

    An Azure Linux VM with SSH access.

    Attach a public IP for admin access (restrict via Network Security Group).

Network Security Group (NSG)

    Allow only SSH (port 22) and HTTP (port 80) from specific IPs.

Azure Storage Account

    For storing files, logs, or application data.

Resource Group

    All resources should be organized within a single resource group for management.

