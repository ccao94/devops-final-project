# Drift test

To check that Terraform catches manual changes, we changed the owner label of the dev namespace by hand with kubectl (owner=someone-else). Running terraform plan -refresh-only on infra/envs/dev reported the difference (drift-detected.txt). 
Then terraform apply set the label back to team-notes, and the next plan showed no changes (drift-fixed.txt).
