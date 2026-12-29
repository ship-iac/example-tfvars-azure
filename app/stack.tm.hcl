stack {
  name  = "app"
  id    = "example-tfvars-azure-app"
  tags  = ["env/dev", "env/prod"]
  after = ["/network"]
}
