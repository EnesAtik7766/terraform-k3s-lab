# Terraform ile GCP üzerinde k3s
1 server + 2 agent. Dış IP yok, SSH sadece IAP, internet çıkışı Cloud NAT.

## Kullanım
    export TF_VAR_project=$(gcloud config get-value project)
    terraform init
    terraform apply
    terraform destroy
