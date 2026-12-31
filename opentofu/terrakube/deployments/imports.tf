# This file imports existing ordinary Terrakube workspaces and OpenBao environment variables into terrakube/deployments during state transfer.

import {
  to = terrakube_workspace_vcs.workspace["idrac-proxy-service"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,b3704273-52ec-40a8-a0dd-953c9dcb4ef3"
}

import {
  to = terrakube_workspace_variable.vault_addr["idrac-proxy-service"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,b3704273-52ec-40a8-a0dd-953c9dcb4ef3,2a8af581-91fb-4520-843e-d93e6fee3138"
}

import {
  to = terrakube_workspace_variable.vault_role_id["idrac-proxy-service"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,b3704273-52ec-40a8-a0dd-953c9dcb4ef3,5cceaa9d-71fb-48d5-8cd1-2598ace661c8"
}

import {
  to = terrakube_workspace_variable.vault_secret_id["idrac-proxy-service"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,b3704273-52ec-40a8-a0dd-953c9dcb4ef3,b6eaf09a-98a4-426c-84cd-54d7358db683"
}

import {
  to = terrakube_workspace_vcs.workspace["kubernetes-monitoring-collingwood"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,930d6fd5-f369-43ad-b61b-848e14ff3978"
}

import {
  to = terrakube_workspace_variable.vault_addr["kubernetes-monitoring-collingwood"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,930d6fd5-f369-43ad-b61b-848e14ff3978,de0fb75a-4849-4fd5-8c2f-db98c1a83b65"
}

import {
  to = terrakube_workspace_variable.vault_role_id["kubernetes-monitoring-collingwood"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,930d6fd5-f369-43ad-b61b-848e14ff3978,f6bcbeb0-8328-453d-9d35-1579d238d104"
}

import {
  to = terrakube_workspace_variable.vault_secret_id["kubernetes-monitoring-collingwood"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,930d6fd5-f369-43ad-b61b-848e14ff3978,0e97a940-3b16-4883-ac43-942596b2a738"
}

import {
  to = terrakube_workspace_vcs.workspace["kubernetes-storage-collingwood"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,83096415-5a51-4204-aaa9-dfce8b9458fd"
}

import {
  to = terrakube_workspace_variable.vault_addr["kubernetes-storage-collingwood"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,83096415-5a51-4204-aaa9-dfce8b9458fd,04e0d214-cfd4-4ca1-83f9-1ebedcec5d6c"
}

import {
  to = terrakube_workspace_variable.vault_role_id["kubernetes-storage-collingwood"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,83096415-5a51-4204-aaa9-dfce8b9458fd,8d27728a-27f4-448f-8d23-3ecfbcaf7208"
}

import {
  to = terrakube_workspace_variable.vault_secret_id["kubernetes-storage-collingwood"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,83096415-5a51-4204-aaa9-dfce8b9458fd,d2fa47e2-384d-4366-b3d6-be2582bf1850"
}

import {
  to = terrakube_workspace_vcs.workspace["kubernetes-storage-suburban"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,e986a677-4c1c-4a12-99e1-3d928dec7f36"
}

import {
  to = terrakube_workspace_variable.vault_addr["kubernetes-storage-suburban"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,e986a677-4c1c-4a12-99e1-3d928dec7f36,c70fd151-2224-4479-b2e9-803be15b215d"
}

import {
  to = terrakube_workspace_variable.vault_role_id["kubernetes-storage-suburban"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,e986a677-4c1c-4a12-99e1-3d928dec7f36,b69d46ba-cb75-48b6-873a-19d0983190bc"
}

import {
  to = terrakube_workspace_variable.vault_secret_id["kubernetes-storage-suburban"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,e986a677-4c1c-4a12-99e1-3d928dec7f36,8c25c8f8-eeb5-4092-9e81-987e9a4ab969"
}

import {
  to = terrakube_workspace_vcs.workspace["kubernetes-tack-prod-collingwood"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,7ef29eca-ade5-4687-8ebc-7c819844e482"
}

import {
  to = terrakube_workspace_variable.vault_addr["kubernetes-tack-prod-collingwood"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,7ef29eca-ade5-4687-8ebc-7c819844e482,3f6921b4-1c6b-4da2-bec8-f37a4db80972"
}

import {
  to = terrakube_workspace_variable.vault_role_id["kubernetes-tack-prod-collingwood"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,7ef29eca-ade5-4687-8ebc-7c819844e482,e5087088-21ec-4011-85b3-941c700df1da"
}

import {
  to = terrakube_workspace_variable.vault_secret_id["kubernetes-tack-prod-collingwood"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,7ef29eca-ade5-4687-8ebc-7c819844e482,486d321e-0336-4e26-8594-35e3a7df5e0a"
}

import {
  to = terrakube_workspace_vcs.workspace["kubernetes-tack-qa-suburban"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,b0f8c30f-5ad7-445c-86a6-5f91e079889f"
}

import {
  to = terrakube_workspace_variable.vault_addr["kubernetes-tack-qa-suburban"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,b0f8c30f-5ad7-445c-86a6-5f91e079889f,b8a4d622-8d54-43fe-885d-45adbed59e7c"
}

import {
  to = terrakube_workspace_variable.vault_role_id["kubernetes-tack-qa-suburban"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,b0f8c30f-5ad7-445c-86a6-5f91e079889f,1b7dfe5b-ea7c-4e7f-9b74-c58eb620f517"
}

import {
  to = terrakube_workspace_variable.vault_secret_id["kubernetes-tack-qa-suburban"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,b0f8c30f-5ad7-445c-86a6-5f91e079889f,28744691-2df4-48fe-91b6-5c1976aac661"
}

import {
  to = terrakube_workspace_vcs.workspace["monitoring-service"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,4e0c4b13-ae03-4310-a2ad-23ec877ed349"
}

import {
  to = terrakube_workspace_variable.vault_addr["monitoring-service"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,4e0c4b13-ae03-4310-a2ad-23ec877ed349,cb7d7910-97a4-4bab-8bbe-9ce8378d7ba5"
}

import {
  to = terrakube_workspace_variable.vault_role_id["monitoring-service"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,4e0c4b13-ae03-4310-a2ad-23ec877ed349,fee2037e-528e-4d78-b088-871b33074db2"
}

import {
  to = terrakube_workspace_variable.vault_secret_id["monitoring-service"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,4e0c4b13-ae03-4310-a2ad-23ec877ed349,13061e03-46bf-4b17-a238-790e4144e86a"
}

import {
  to = terrakube_workspace_vcs.workspace["p8z68"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,8d46f02e-ef6b-4308-8271-e27fa7881cda"
}

import {
  to = terrakube_workspace_variable.vault_addr["p8z68"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,8d46f02e-ef6b-4308-8271-e27fa7881cda,88589aee-7dcc-453c-a59d-9fb0b4c744a8"
}

import {
  to = terrakube_workspace_variable.vault_role_id["p8z68"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,8d46f02e-ef6b-4308-8271-e27fa7881cda,dcd99d75-0234-452b-a4d5-746fac0925ec"
}

import {
  to = terrakube_workspace_variable.vault_secret_id["p8z68"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,8d46f02e-ef6b-4308-8271-e27fa7881cda,5f1ab7b1-6233-494c-9b43-4a5247eeae08"
}

import {
  to = terrakube_workspace_vcs.workspace["proxmox-access-p8z68"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,5eaeabc3-e3d4-4342-87d3-69d0e49c5498"
}

import {
  to = terrakube_workspace_variable.vault_addr["proxmox-access-p8z68"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,5eaeabc3-e3d4-4342-87d3-69d0e49c5498,9e57cbc6-ac6c-4dd1-baf6-6ae10767d9bf"
}

import {
  to = terrakube_workspace_variable.vault_role_id["proxmox-access-p8z68"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,5eaeabc3-e3d4-4342-87d3-69d0e49c5498,9cdf2ba3-dff2-4d5f-9d12-9db630222228"
}

import {
  to = terrakube_workspace_variable.vault_secret_id["proxmox-access-p8z68"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,5eaeabc3-e3d4-4342-87d3-69d0e49c5498,675ec797-686b-4926-aed7-c769cf53abbf"
}

import {
  to = terrakube_workspace_vcs.workspace["proxmox-access-r640"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,1c4cb289-4fcd-4264-ac71-86a284ef9e6c"
}

import {
  to = terrakube_workspace_variable.vault_addr["proxmox-access-r640"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,1c4cb289-4fcd-4264-ac71-86a284ef9e6c,df27db9b-0af0-41db-8747-e00282c77ce7"
}

import {
  to = terrakube_workspace_variable.vault_role_id["proxmox-access-r640"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,1c4cb289-4fcd-4264-ac71-86a284ef9e6c,66c22a45-e1e0-4b5d-906a-2fbf50e544e2"
}

import {
  to = terrakube_workspace_variable.vault_secret_id["proxmox-access-r640"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,1c4cb289-4fcd-4264-ac71-86a284ef9e6c,71683490-affd-409e-85d4-b1bf7dc2c0b8"
}

import {
  to = terrakube_workspace_vcs.workspace["proxmox-access-xr11"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,c29410b8-3a2a-4380-9b89-175ab1b85e46"
}

import {
  to = terrakube_workspace_variable.vault_addr["proxmox-access-xr11"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,c29410b8-3a2a-4380-9b89-175ab1b85e46,8ee1e3d9-3a34-4be8-9aae-d1db980fc5bd"
}

import {
  to = terrakube_workspace_variable.vault_role_id["proxmox-access-xr11"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,c29410b8-3a2a-4380-9b89-175ab1b85e46,b87a46e3-d0a5-4435-95fa-710e340bd46e"
}

import {
  to = terrakube_workspace_variable.vault_secret_id["proxmox-access-xr11"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,c29410b8-3a2a-4380-9b89-175ab1b85e46,bb75eda7-dc01-4627-8009-26cb3e1a4649"
}

import {
  to = terrakube_workspace_vcs.workspace["r640"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,b3326332-d733-44ea-897b-a47cd810039c"
}

import {
  to = terrakube_workspace_variable.vault_addr["r640"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,b3326332-d733-44ea-897b-a47cd810039c,574208ec-7c45-436d-bc56-7ad76ae91588"
}

import {
  to = terrakube_workspace_variable.vault_role_id["r640"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,b3326332-d733-44ea-897b-a47cd810039c,38773468-654e-42a1-ae64-13742aba0252"
}

import {
  to = terrakube_workspace_variable.vault_secret_id["r640"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,b3326332-d733-44ea-897b-a47cd810039c,530a3140-f6ae-4846-89ba-3c70587dccaf"
}

import {
  to = terrakube_workspace_vcs.workspace["seaweedfs-collingwood"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,0d3fbee7-2da1-402c-ae43-b727eac111d9"
}

import {
  to = terrakube_workspace_variable.vault_addr["seaweedfs-collingwood"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,0d3fbee7-2da1-402c-ae43-b727eac111d9,62308a0d-4f6a-4906-bfb5-7ffa114bddc1"
}

import {
  to = terrakube_workspace_variable.vault_role_id["seaweedfs-collingwood"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,0d3fbee7-2da1-402c-ae43-b727eac111d9,05cf4acc-f134-47c7-890a-939510c66c71"
}

import {
  to = terrakube_workspace_variable.vault_secret_id["seaweedfs-collingwood"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,0d3fbee7-2da1-402c-ae43-b727eac111d9,2ef2585e-a0fc-4bd7-a639-778b9138c695"
}

import {
  to = terrakube_workspace_vcs.workspace["seaweedfs-suburban"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,c25aef15-0395-48ab-a5e5-297db01a1c4a"
}

import {
  to = terrakube_workspace_variable.vault_addr["seaweedfs-suburban"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,c25aef15-0395-48ab-a5e5-297db01a1c4a,3e0bff87-1a21-4927-9b12-b1a7ad0b9438"
}

import {
  to = terrakube_workspace_variable.vault_role_id["seaweedfs-suburban"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,c25aef15-0395-48ab-a5e5-297db01a1c4a,22a506e1-b535-423a-8e89-4913eaafea52"
}

import {
  to = terrakube_workspace_variable.vault_secret_id["seaweedfs-suburban"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,c25aef15-0395-48ab-a5e5-297db01a1c4a,88716e2b-fb9d-4181-a6e9-2568348f3e7a"
}

import {
  to = terrakube_workspace_vcs.workspace["secrets-sso"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,6bff0f6f-b1d0-4b8f-821f-bd78ba6e21b3"
}

import {
  to = terrakube_workspace_variable.vault_addr["secrets-sso"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,6bff0f6f-b1d0-4b8f-821f-bd78ba6e21b3,c70bd68d-027f-48a2-8b4c-52a89d366ceb"
}

import {
  to = terrakube_workspace_variable.vault_role_id["secrets-sso"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,6bff0f6f-b1d0-4b8f-821f-bd78ba6e21b3,a6d43d2a-1531-4f67-b369-58419095bb78"
}

import {
  to = terrakube_workspace_variable.vault_secret_id["secrets-sso"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,6bff0f6f-b1d0-4b8f-821f-bd78ba6e21b3,f040e9b4-6ab1-4d24-bbaa-409cef13f14a"
}

import {
  to = terrakube_workspace_vcs.workspace["shared-apt"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,ea55dbbf-c94b-4c6b-ae01-10c5dfe8fa45"
}

import {
  to = terrakube_workspace_variable.vault_addr["shared-apt"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,ea55dbbf-c94b-4c6b-ae01-10c5dfe8fa45,70daf823-cdb0-41e7-980f-3932a334f5d5"
}

import {
  to = terrakube_workspace_variable.vault_role_id["shared-apt"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,ea55dbbf-c94b-4c6b-ae01-10c5dfe8fa45,4fee7181-1c50-4ece-bff3-fae9b02b1815"
}

import {
  to = terrakube_workspace_variable.vault_secret_id["shared-apt"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,ea55dbbf-c94b-4c6b-ae01-10c5dfe8fa45,e6cf27d7-5d95-49b0-ad77-ec0f0613a37c"
}

import {
  to = terrakube_workspace_vcs.workspace["shared-cloudflare-dns"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,0650a31f-81c2-4e9d-a161-6cafe8dfd3d4"
}

import {
  to = terrakube_workspace_variable.vault_addr["shared-cloudflare-dns"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,0650a31f-81c2-4e9d-a161-6cafe8dfd3d4,e711d818-1540-41ee-9853-8dd097b93cad"
}

import {
  to = terrakube_workspace_variable.vault_role_id["shared-cloudflare-dns"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,0650a31f-81c2-4e9d-a161-6cafe8dfd3d4,51618e96-f027-4263-80f8-7741931eebdd"
}

import {
  to = terrakube_workspace_variable.vault_secret_id["shared-cloudflare-dns"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,0650a31f-81c2-4e9d-a161-6cafe8dfd3d4,fb7d0662-0c49-4fe5-8bf7-1171bc870b45"
}

import {
  to = terrakube_workspace_vcs.workspace["shared-cloudflare-r2"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,14a8e324-fe97-489d-bbee-00b820bb2446"
}

import {
  to = terrakube_workspace_variable.vault_addr["shared-cloudflare-r2"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,14a8e324-fe97-489d-bbee-00b820bb2446,dac6eee9-f353-489f-9507-3462df190c29"
}

import {
  to = terrakube_workspace_variable.vault_role_id["shared-cloudflare-r2"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,14a8e324-fe97-489d-bbee-00b820bb2446,5321ed3d-f0c4-456c-a297-ec14081576bd"
}

import {
  to = terrakube_workspace_variable.vault_secret_id["shared-cloudflare-r2"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,14a8e324-fe97-489d-bbee-00b820bb2446,68f3c316-f149-4d58-a9b4-913639ff964e"
}

import {
  to = terrakube_workspace_vcs.workspace["shared-cloudflare-tokens"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,d5edb3d7-db77-4dc5-b6e2-f05da26024d7"
}

import {
  to = terrakube_workspace_variable.vault_addr["shared-cloudflare-tokens"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,d5edb3d7-db77-4dc5-b6e2-f05da26024d7,a94b886e-774e-4aaa-b337-2796cf9d9f31"
}

import {
  to = terrakube_workspace_variable.vault_role_id["shared-cloudflare-tokens"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,d5edb3d7-db77-4dc5-b6e2-f05da26024d7,9b49684e-813e-4673-a269-55ae6eb17484"
}

import {
  to = terrakube_workspace_variable.vault_secret_id["shared-cloudflare-tokens"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,d5edb3d7-db77-4dc5-b6e2-f05da26024d7,8d6d1d68-4bfe-4a01-bfcf-e76c1808c7df"
}

import {
  to = terrakube_workspace_vcs.workspace["shared-cloudflare-waf"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,a3b52e9a-c2b2-4714-9647-03078d12bf55"
}

import {
  to = terrakube_workspace_variable.vault_addr["shared-cloudflare-waf"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,a3b52e9a-c2b2-4714-9647-03078d12bf55,bb965d26-48bb-44cc-8ad9-7a7466b259c7"
}

import {
  to = terrakube_workspace_variable.vault_role_id["shared-cloudflare-waf"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,a3b52e9a-c2b2-4714-9647-03078d12bf55,1523576d-80d7-4bcf-9f54-7b87da0a7d13"
}

import {
  to = terrakube_workspace_variable.vault_secret_id["shared-cloudflare-waf"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,a3b52e9a-c2b2-4714-9647-03078d12bf55,d7b547c5-b7ba-44a3-ba02-de2dd54c4396"
}

import {
  to = terrakube_workspace_vcs.workspace["shared-cloudflare-waf-silver-flare"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,9fed2581-f92c-42d8-ac1c-b1871c240827"
}

import {
  to = terrakube_workspace_variable.vault_addr["shared-cloudflare-waf-silver-flare"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,9fed2581-f92c-42d8-ac1c-b1871c240827,2da05147-d437-443f-8821-e2c1bb943da1"
}

import {
  to = terrakube_workspace_variable.vault_role_id["shared-cloudflare-waf-silver-flare"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,9fed2581-f92c-42d8-ac1c-b1871c240827,cce2b3d1-a9f4-47b1-b765-41619d77d3fe"
}

import {
  to = terrakube_workspace_variable.vault_secret_id["shared-cloudflare-waf-silver-flare"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,9fed2581-f92c-42d8-ac1c-b1871c240827,c11bdfb6-11d1-4bf8-aba0-07383b7cd6e5"
}

import {
  to = terrakube_workspace_vcs.workspace["shared-cloudflare-zero-trust"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,252a0d38-c03c-49b5-ac2b-91a4a7a45f59"
}

import {
  to = terrakube_workspace_variable.vault_addr["shared-cloudflare-zero-trust"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,252a0d38-c03c-49b5-ac2b-91a4a7a45f59,1b230c4a-69b3-4418-8f62-2bc4f7cc31cd"
}

import {
  to = terrakube_workspace_variable.vault_role_id["shared-cloudflare-zero-trust"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,252a0d38-c03c-49b5-ac2b-91a4a7a45f59,ffbd8f4a-b143-435e-a0fc-dfaa149aae58"
}

import {
  to = terrakube_workspace_variable.vault_secret_id["shared-cloudflare-zero-trust"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,252a0d38-c03c-49b5-ac2b-91a4a7a45f59,a7d3f4d8-8503-470f-9047-faeafdac7cd8"
}

import {
  to = terrakube_workspace_vcs.workspace["shared-google-workspace"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,98dc78f7-804f-4444-95e5-872de49c13d0"
}

import {
  to = terrakube_workspace_variable.vault_addr["shared-google-workspace"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,98dc78f7-804f-4444-95e5-872de49c13d0,99524ffe-8397-4fed-a882-216ece39d9e4"
}

import {
  to = terrakube_workspace_variable.vault_role_id["shared-google-workspace"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,98dc78f7-804f-4444-95e5-872de49c13d0,5958b3e3-6bc1-4ad1-8e22-5aee0dc222c8"
}

import {
  to = terrakube_workspace_variable.vault_secret_id["shared-google-workspace"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,98dc78f7-804f-4444-95e5-872de49c13d0,d24c1b0d-53a4-496b-83e0-18907c02c68b"
}

import {
  to = terrakube_workspace_vcs.workspace["shared-tailscale"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,72328fa0-6798-44a3-9730-0b7789c0c833"
}

import {
  to = terrakube_workspace_variable.vault_addr["shared-tailscale"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,72328fa0-6798-44a3-9730-0b7789c0c833,6e2ef65a-d875-4890-9424-d9f677947489"
}

import {
  to = terrakube_workspace_variable.vault_role_id["shared-tailscale"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,72328fa0-6798-44a3-9730-0b7789c0c833,c77c7c56-e4fc-402c-8b25-630cfe870ffb"
}

import {
  to = terrakube_workspace_variable.vault_secret_id["shared-tailscale"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,72328fa0-6798-44a3-9730-0b7789c0c833,7d7a0200-e3d1-49b8-8676-c26d11bbe1a6"
}

import {
  to = terrakube_workspace_vcs.workspace["tack-prod"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,0d98c466-dea8-4bc9-8fb1-ad7c56ae5dac"
}

import {
  to = terrakube_workspace_variable.vault_addr["tack-prod"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,0d98c466-dea8-4bc9-8fb1-ad7c56ae5dac,8229a539-116c-4f3e-90f9-6fb3ac30fd49"
}

import {
  to = terrakube_workspace_variable.vault_role_id["tack-prod"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,0d98c466-dea8-4bc9-8fb1-ad7c56ae5dac,39665244-ce7f-4754-b4f6-43cdadd3f10a"
}

import {
  to = terrakube_workspace_variable.vault_secret_id["tack-prod"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,0d98c466-dea8-4bc9-8fb1-ad7c56ae5dac,57df6ba7-466b-4528-9034-5f3f34665429"
}

import {
  to = terrakube_workspace_vcs.workspace["tack-qa"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,36a23497-1731-496c-8ba1-b8b8513388be"
}

import {
  to = terrakube_workspace_variable.vault_addr["tack-qa"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,36a23497-1731-496c-8ba1-b8b8513388be,e69c618f-89c0-42a3-8b87-0dd448e1a6d5"
}

import {
  to = terrakube_workspace_variable.vault_role_id["tack-qa"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,36a23497-1731-496c-8ba1-b8b8513388be,501b8c15-a4e0-472f-8dc8-c46164a3d787"
}

import {
  to = terrakube_workspace_variable.vault_secret_id["tack-qa"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,36a23497-1731-496c-8ba1-b8b8513388be,53b3923b-3631-4c7d-a369-bb618a7c5f49"
}

import {
  to = terrakube_workspace_vcs.workspace["xr11"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,37637377-2ec4-4c63-9f6b-ac542274222b"
}

import {
  to = terrakube_workspace_variable.vault_addr["xr11"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,37637377-2ec4-4c63-9f6b-ac542274222b,0ac92419-ae3f-4cfd-a646-b5ad2878d99f"
}

import {
  to = terrakube_workspace_variable.vault_role_id["xr11"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,37637377-2ec4-4c63-9f6b-ac542274222b,f3971d09-e186-45d4-96a9-912dde4af7ab"
}

import {
  to = terrakube_workspace_variable.vault_secret_id["xr11"]
  id = "7efc00c8-a0b2-457b-bc78-61cf48a59871,37637377-2ec4-4c63-9f6b-ac542274222b,3f8ef33a-505a-4f83-9bf0-395f03dee9da"
}
