terraform {
  backend "s3" {
    bucket       = "wl-lamp-bucket"
    key          = "terraform.tfstate"
    region       = "us-east-2"
    use_lockfile = true
  }
}