
# VARIABLES VLAN
############################################
# ether1 = WAN
# ether2-ether5 = LAN
# bridge = BR-LAN


# BRIDGE VLAN AWARE
############################################
/interface bridge add name=BR-LAN vlan-filtering=yes protocol-mode=rstp

/interface bridge port
add bridge=BR-LAN interface=ether2 pvid=10
add bridge=BR-LAN interface=ether3 pvid=20
add bridge=BR-LAN interface=ether4 pvid=20
add bridge=BR-LAN interface=ether5 pvid=30


# VLANs SUR BRIDGE
############################################
/interface vlan
add name=VLAN10-ADMIN vlan-id=10 interface=BR-LAN
add name=VLAN20-STAFF vlan-id=20 interface=BR-LAN
add name=VLAN30-GUEST vlan-id=30 interface=BR-LAN


# TABLE VLAN BRIDGE
############################################
/interface bridge vlan
add bridge=BR-LAN vlan-ids=10 tagged=BR-LAN untagged=ether2
add bridge=BR-LAN vlan-ids=20 tagged=BR-LAN untagged=ether3,ether4
add bridge=BR-LAN vlan-ids=30 tagged=BR-LAN untagged=ether5


# ADRESSES IP
############################################
/ip address
add address=192.168.10.1/24 interface=VLAN10-ADMIN comment=ADMIN
add address=192.168.20.1/24 interface=VLAN20-STAFF comment=STAFF
add address=192.168.30.1/24 interface=VLAN30-GUEST comment=GUEST


# DHCP POOLS
############################################
/ip pool
add name=POOL-ADMIN ranges=192.168.10.50-192.168.10.100
add name=POOL-STAFF ranges=192.168.20.50-192.168.20.200
add name=POOL-GUEST ranges=192.168.30.50-192.168.30.250


# DHCP SERVERS
############################################
/ip dhcp-server
add name=DHCP-ADMIN interface=VLAN10-ADMIN address-pool=POOL-ADMIN disabled=no
add name=DHCP-STAFF interface=VLAN20-STAFF address-pool=POOL-STAFF disabled=no
add name=DHCP-GUEST interface=VLAN30-GUEST address-pool=POOL-GUEST disabled=no

/ip dhcp-server network
add address=192.168.10.0/24 gateway=192.168.10.1 dns-server=192.168.10.1
add address=192.168.20.0/24 gateway=192.168.20.1 dns-server=192.168.20.1
add address=192.168.30.0/24 gateway=192.168.30.1 dns-server=8.8.8.8,1.1.1.1


# WAN INTERNET
############################################
/ip dhcp-client add interface=ether1 disabled=no


# DNS
############################################
/ip dns set servers=1.1.1.1,8.8.8.8 allow-remote-requests=yes


# NAT
############################################
/ip firewall nat
add chain=srcnat out-interface=ether1 action=masquerade comment="NAT INTERNET"


# FIREWALL - INPUT
############################################
/ip firewall filter
add chain=input connection-state=established,related action=accept
add chain=input connection-state=invalid action=drop
add chain=input in-interface=VLAN10-ADMIN action=accept comment="ADMIN FULL ACCESS"
add chain=input protocol=icmp limit=5,10 action=accept
add chain=input action=drop comment="DROP INPUT"


# FIREWALL - FORWARD
############################################
# Established
/ip firewall filter add chain=forward connection-state=established,related action=accept
/ip firewall filter add chain=forward connection-state=invalid action=drop

# Staff -> Internet
/ip firewall filter add chain=forward in-interface=VLAN20-STAFF out-interface=ether1 action=accept

# Guest -> Internet ONLY
/ip firewall filter add chain=forward in-interface=VLAN30-GUEST out-interface=ether1 action=accept

# Guest BLOCK LAN
/ip firewall filter add chain=forward in-interface=VLAN30-GUEST out-interface=BR-LAN action=drop comment="GUEST ISOLATION"

# Admin full access
/ip firewall filter add chain=forward in-interface=VLAN10-ADMIN action=accept

# Drop all
/ip firewall filter add chain=forward action=drop comment="DROP OTHER FORWARD"


# SERVICES SÉCURISÉS
############################################
/ip service disable telnet
/ip service disable ftp
/ip service disable www
/ip service disable api
/ip service disable api-ssl
/ip service set ssh port=2222
/ip service set winbox address=192.168.10.0/24


# FIN CONFIG VLAN ENTREPRISE
############################################
