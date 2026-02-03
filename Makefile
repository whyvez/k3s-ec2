.PHONY: init plan apply destroy ssh kubeconfig ansible clean clean-all keypair auth export-creds

KEY_NAME ?= k3s-cluster-key
KEY_FILE ?= $(KEY_NAME).pem

init: keypair
	@if [ ! -f "terraform.tfvars" ]; then \
		cp terraform.tfvars.example terraform.tfvars; \
		echo "Created terraform.tfvars from example"; \
	fi
	tofu init

keypair:
	@if [ ! -f "$(KEY_FILE)" ]; then \
		echo "Creating AWS key pair '$(KEY_NAME)'..."; \
		aws ec2 create-key-pair --key-name $(KEY_NAME) --query 'KeyMaterial' --output text > $(KEY_FILE) 2>/dev/null || \
		(echo "Key pair '$(KEY_NAME)' already exists in AWS. Importing..." && rm -f $(KEY_FILE)); \
		if [ -f "$(KEY_FILE)" ]; then \
			chmod 400 $(KEY_FILE); \
			echo "Private key saved to $(KEY_FILE)"; \
		fi; \
	else \
		echo "Key file $(KEY_FILE) already exists, skipping creation"; \
	fi

plan:
	tofu plan

apply:
	tofu apply

destroy:
	tofu destroy

ssh:
	@tofu output -raw ssh_command | sh

kubeconfig:
	@echo "Fetching kubeconfig..."
	@IP=$$(tofu output -raw instance_public_ip) && \
	KEY=$$(tofu output -raw ssh_command | sed 's/ssh -i \([^ ]*\).*/\1/') && \
	scp -i $$KEY ubuntu@$$IP:/etc/rancher/k3s/k3s.yaml ./kubeconfig.yaml && \
	sed -i '' "s/127.0.0.1/$$IP/g" ./kubeconfig.yaml && \
	echo "Kubeconfig saved to ./kubeconfig.yaml"

ansible:
	ANSIBLE_HOST_KEY_CHECKING=False ansible-playbook -i ansible/inventory.ini ansible/playbook.yml

clean:
	rm -rf .terraform .terraform.lock.hcl terraform.tfstate* ansible/inventory.ini kubeconfig.yaml

clean-all: clean
	@if [ -f "$(KEY_FILE)" ]; then \
		echo "Deleting AWS key pair '$(KEY_NAME)'..."; \
		aws ec2 delete-key-pair --key-name $(KEY_NAME) 2>/dev/null || true; \
		rm -f $(KEY_FILE); \
		echo "Key pair deleted"; \
	fi
