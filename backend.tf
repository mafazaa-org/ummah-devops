

resource "digitalocean_app" "dev_backend" {
  spec {
    name   = "ummah-api-dev"
    region = "blr"
    

    service {
      name               = "api"
      instance_count     = 1
      instance_size_slug = "basic-xs"

      git {
        repo_clone_url = var.nest_github_repo
        branch         = "dev"
      }

      build_command = "npm install && npm run build"
      run_command   = "npm run start"

      http_port = 3000

      env {
        key   = "NODE_ENV"
        value = "development"
        type  = "GENERAL"
      }

      env {
        key   = "PORT"
        value = "3000"
        type  = "GENERAL"
      }

      env {
        key   = "MONGODB_URI"
        value = var.dev_mongodb_connection_string
        type  = "SECRET"
      }

      env {
        key   = "JWT_SECRET"
        value = "your-super-secret-jwt-key-change-this-in-production"
        type  = "SECRET"
      }

      env {
        key   = "JWT_EXPIRES_IN"
        value = "15m"
        type  = "SECRET"
      }

      env {
        key   = "BCRYPT_ROUNDS"
        value = "12"
        type  = "GENERAL"
      }

      env {
        key   = "RATE_LIMIT_TTL"
        value = "60"
        type  = "GENERAL"
      }

      env {
        key   = "RATE_LIMIT_MAX"
        value = "100"
        type  = "GENERAL"
      }
      
    }

    
  }
}

