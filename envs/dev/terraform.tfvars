vpc_cidr           = "10.20.0.0/16"
enable_nat_gateway = false
# Demo page is public on HTTP 80 in dev. No SSH: access is through SSM.
app_ingress_cidrs = ["0.0.0.0/0"]
