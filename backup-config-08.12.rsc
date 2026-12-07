# 2026-12-08 01:10:43 by RouterOS 7.25.1
# system id = CU48COUgqZN
#
/ip dhcp-server network
add address=10.10.0.0/24 dns-server=8.8.8.8 gateway=10.10.0.1
/ip dns static
add address=10.10.0.252 match-subdomain=yes name=home type=A
/ip pool
add name=pool-msk-lan ranges=10.10.0.50-10.10.0.254
/interface ethernet
set [ find default-name=ether1 ] disable-running-check=no
set [ find default-name=ether2 ] disable-running-check=no
/interface wireguard
add listen-port=13231 mtu=1420 name=wg-spb
/interface wireguard peers
add allowed-address=172.16.100.2/30,10.20.0.0/24 !client-listen-port \
    endpoint-address=192.168.20.10 endpoint-port=13231 interface=wg-spb name=\
    peer1 persistent-keepalive=25s public-key=\
    "papQeRrxvb1v1JB6gCIgXsNrTATfjnFFt1l5YvhaWVU="
/ip address
add address=192.168.10.10/24 interface=ether1 network=192.168.10.0
add address=10.10.0.1/24 interface=ether2 network=10.10.0.0
add address=172.16.100.1/30 interface=wg-spb network=172.16.100.0
/ip dhcp-server
add address-pool=pool-msk-lan interface=ether2 lease-time=1h name=dhcp-msk
/ip dhcp-server lease
add address=10.10.0.15 comment="k3s node" mac-address=08:00:27:EC:D8:0B \
    server=dhcp-msk
add address=10.10.0.16 comment="Docker VM" mac-address=08:00:27:C2:A8:EF \
    server=dhcp-msk
add address=10.10.0.252 client-id=\
    ff:af:81:8f:7d:0:2:0:0:ab:11:b2:7b:8b:2f:8b:88:51:bb mac-address=\
    08:00:27:D6:12:01 server=dhcp-msk
add address=10.10.0.249 client-id=\
    ff:af:81:8f:7d:0:2:0:0:ab:11:b9:6a:f8:ea:81:20:43:1e mac-address=\
    08:00:27:16:A3:1F server=dhcp-msk
add address=10.10.0.248 client-id=\
    ff:af:81:8f:7d:0:2:0:0:ab:11:f9:1f:95:34:6a:fc:77:b7 mac-address=\
    08:00:27:D8:D6:57 server=dhcp-msk
/ip dns
set allow-remote-requests=yes servers=192.168.10.1
/ip firewall filter
add action=accept chain=input comment="DNS from lab" dst-port=53 protocol=udp \
    src-address=10.10.0.0/24
add action=accept chain=input dst-port=13231 protocol=udp
/ip firewall nat
add action=dst-nat chain=dstnat comment=k3s-ingress dst-port=80 protocol=tcp \
    src-address=192.168.1.100 to-addresses=10.10.0.15 to-ports=80
add action=dst-nat chain=dstnat comment=k3s-ingress dst-port=443 protocol=tcp \
    src-address=192.168.1.100 to-addresses=10.10.0.15 to-ports=443
/ip route
add dst-address=0.0.0.0/0 gateway=192.168.10.1
add dst-address=10.20.0.0/24 gateway=wg-spb
