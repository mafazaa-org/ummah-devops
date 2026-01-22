resource "digitalocean_project" "ummah_dev" {
  name        = "ummah-dev"
  purpose     = "Class project / Educational purposes"
  environment = "Development"

  resources = [
    digitalocean_app.dev_backend.urn
  ]
}

