# ummah DevOps - Terraform Infrastructure

This repository contains Terraform Infrastructure as Code (IaC) for deploying a NestJS API to DigitalOcean App Platform with MongoDB Atlas as the managed database.

## Architecture

The infrastructure deploys:
- **NestJS API** on DigitalOcean App Platform (serverless/managed containers)
- **MongoDB Atlas** as the managed database (external service)
- **Environment-specific** configuration for dev/prod environments

## Prerequisites

1. **DigitalOcean Account**
   - Create an account at [DigitalOcean](https://www.digitalocean.com)
   - Generate an API token from [API Tokens](https://cloud.digitalocean.com/account/api/tokens)
   - The token needs `write` permissions

2. **MongoDB Atlas Account**
   - Create an account at [MongoDB Atlas](https://www.mongodb.com/cloud/atlas)
   - Create a cluster and database
   - Get the connection string from Atlas dashboard

3. **Terraform**
   - Install Terraform >= 1.0 from [terraform.io](https://www.terraform.io/downloads)
   - Verify installation: `terraform version`

4. **GitHub Repository** (optional, if using Git-based deployment)
   - Your NestJS API code in a GitHub repository
   - Repository should have a `package.json` with build and start scripts

## Setup Instructions

### 1. Clone and Configure

```bash
# Clone the repository
git clone <repository-url>
cd ummah-devops

# Copy the example variables file
cp terraform.tfvars.example terraform.tfvars
```

### 2. Configure Variables

Edit `terraform.tfvars` and set the following required variables:

```hcl
do_token                  = "your-digitalocean-api-token"
mongodb_connection_string = "mongodb+srv://user:pass@cluster.mongodb.net/db"
github_repo              = "your-username/your-repo-name"
```

### 3. Initialize Terraform

```bash
terraform init
```

This will download the DigitalOcean provider plugin.

### 4. Review the Plan

```bash
terraform plan
```

Review the changes that will be made to ensure everything is correct.

### 5. Apply the Infrastructure

```bash
terraform apply
```

Type `yes` when prompted to create the resources.

### 6. Get Application URL

After deployment, get your application URL:

```bash
terraform output app_url
```

## Configuration

### Environment Variables

The following environment variables are automatically configured:

- `NODE_ENV`: Set to the value of `node_env` variable (default: "development")
- `PORT`: Set to the value of `http_port` variable (default: 3000)
- `MONGODB_URI`: MongoDB Atlas connection string (marked as SECRET)

You can add additional environment variables using the `additional_env_vars` variable in `terraform.tfvars`.

### Instance Sizing (Dev Environment)

The default configuration uses minimal resources for dev:
- **Instance Count**: 1
- **Instance Size**: `basic-xxs` (512MB RAM, 1 vCPU)

For production, consider:
- **Instance Count**: 2+ (for high availability)
- **Instance Size**: `professional-xs` or larger

### Health Checks

The application includes health check configuration:
- **Path**: `/health` (default)
- **Initial Delay**: 10 seconds
- **Period**: 10 seconds
- **Timeout**: 5 seconds

Ensure your NestJS API has a `/health` endpoint. Example:

```typescript
@Get('health')
health() {
  return { status: 'ok' };
}
```

## MongoDB Atlas Setup

### Manual Setup (Recommended for Dev)

1. Go to [MongoDB Atlas](https://www.mongodb.com/cloud/atlas)
2. Create a new cluster (free tier available)
3. Create a database user
4. Whitelist IP addresses (or use `0.0.0.0/0` for dev)
5. Get the connection string from "Connect" → "Connect your application"

### Terraform Setup (Optional)

MongoDB Atlas can be managed via Terraform using the [MongoDB Atlas Provider](https://registry.terraform.io/providers/mongodb/mongodbatlas/latest/docs). This requires:
- MongoDB Atlas API keys
- Additional Terraform configuration

For dev environments, manual setup is often simpler.

## NestJS Application Requirements

Your NestJS application should:

1. **Build Script**: Have `npm run build` in `package.json`
2. **Start Script**: Have `npm run start:prod` in `package.json`
3. **Health Endpoint**: Expose a `/health` endpoint for health checks
4. **Port Configuration**: Use the `PORT` environment variable (default: 3000)
5. **MongoDB Connection**: Use `MONGODB_URI` environment variable

Example `package.json` scripts:

```json
{
  "scripts": {
    "build": "nest build",
    "start:prod": "node dist/main"
  }
}
```

## File Structure

```
.
├── main.tf                    # Main Terraform configuration
├── variables.tf               # Variable definitions
├── outputs.tf                 # Output values
├── terraform.tfvars.example   # Example variable values
├── terraform.tfvars           # Your actual variables (not in git)
├── .gitignore                 # Git ignore rules
└── README.md                  # This file
```

## Common Commands

```bash
# Initialize Terraform
terraform init

# Plan changes
terraform plan

# Apply changes
terraform apply

# Destroy infrastructure
terraform destroy

# View outputs
terraform output

# View specific output
terraform output app_url

# Format Terraform files
terraform fmt

# Validate configuration
terraform validate
```

## Updating Infrastructure

To update the infrastructure:

1. Modify the Terraform files as needed
2. Run `terraform plan` to preview changes
3. Run `terraform apply` to apply changes

DigitalOcean App Platform will automatically redeploy if:
- `auto_deploy` is set to `true` (default)
- You push changes to the configured GitHub branch

## Destroying Infrastructure

To destroy all resources:

```bash
terraform destroy
```

**Warning**: This will delete your application and all associated resources. Make sure you have backups if needed.

## Troubleshooting

### Application Not Starting

1. Check logs in DigitalOcean dashboard
2. Verify environment variables are set correctly
3. Ensure MongoDB connection string is valid
4. Check that health check endpoint exists

### MongoDB Connection Issues

1. Verify connection string format
2. Check IP whitelist in MongoDB Atlas
3. Ensure database user has correct permissions
4. Test connection string locally

### Terraform Errors

1. Verify API token has correct permissions
2. Check Terraform version (>= 1.0)
3. Run `terraform init` to update providers
4. Validate configuration with `terraform validate`

## Security Notes

- Never commit `terraform.tfvars` to version control (it's in `.gitignore`)
- Use DigitalOcean's secret management for sensitive values
- Rotate API tokens regularly
- Use MongoDB Atlas IP whitelisting in production
- Consider using Terraform Cloud or similar for state management in teams

## Cost Considerations (Dev Environment)

- **App Platform Basic-XXS**: ~$5/month
- **MongoDB Atlas Free Tier**: Free (512MB storage)
- **Total**: ~$5/month for dev environment

## Next Steps

- Set up production environment configuration
- Configure CI/CD pipelines
- Set up monitoring and alerting
- Implement backup strategies
- Configure custom domains

## Support

For issues or questions:
- [DigitalOcean Documentation](https://docs.digitalocean.com/)
- [Terraform DigitalOcean Provider](https://registry.terraform.io/providers/digitalocean/digitalocean/latest/docs)
- [MongoDB Atlas Documentation](https://docs.atlas.mongodb.com/)
