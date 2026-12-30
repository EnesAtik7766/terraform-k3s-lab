# Terraform ile GCP üzerinde k3s
1 server + 2 agent. Dış IP yok, SSH sadece IAP, internet çıkışı Cloud NAT.

## Kullanım
    export TF_VAR_project=$(gcloud config get-value project)
    terraform init
    terraform apply
    terraform destroy

## Ekran görüntüleri
### Sanal makineler
![3 VM](images/vm.png)

### Ağ, subnet ve firewall
![Ağ ve firewall](images/ag.png)
