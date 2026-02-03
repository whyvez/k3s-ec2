[k3s_server]
k3s-master ansible_host=${k3s_ip} ansible_user=ubuntu ansible_ssh_private_key_file=${private_key_path}

[k3s_server:vars]
ansible_python_interpreter=/usr/bin/python3
