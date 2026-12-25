1. ISP
# ISP1
/system identity set name=ISP1
/ip dhcp-client remove [find]
/ip address
add address=10.1.0.1/30 interface=ether1
add address=10.1.1.1/30 interface=ether2
add address=10.1.2.1/30 interface=ether3
# ISP2
/system identity set name=ISP2
/ip dhcp-client remove [find]
/ip address
add address=10.2.0.1/30 interface=ether1
add address=10.2.1.1/30 interface=ether2
add address=10.2.2.1/30 interface=ether3

2. IP dan interface WireGuard
# R-PUSAT
/system identity set name=R-PUSAT
/ip dhcp-client remove [find]
/ip address
add address=10.1.0.2/30 interface=ether1
add address=10.2.0.2/30 interface=ether2
add address=192.168.100.1/24 interface=ether3
/ip route
add dst-address=10.1.0.0/16 gateway=10.1.0.1
add dst-address=10.2.0.0/16 gateway=10.2.0.1
/interface wireguard
add name=wg-isp1 listen-port=13231
add name=wg-isp2 listen-port=13232
/ip address
add address=172.16.1.1/24 interface=wg-isp1
add address=172.16.2.1/24 interface=wg-isp2

# R-CAB1
/system identity set name=R-CAB1
/ip dhcp-client remove [find]
/ip address
add address=10.1.1.2/30 interface=ether1
add address=10.2.1.2/30 interface=ether2
add address=192.168.10.1/24 interface=ether3
/ip route
add dst-address=10.1.0.0/16 gateway=10.1.1.1
add dst-address=10.2.0.0/16 gateway=10.2.1.1
/interface wireguard
add name=wg-isp1 listen-port=13231
add name=wg-isp2 listen-port=13232
/ip address
add address=172.16.1.2/24 interface=wg-isp1
add address=172.16.2.2/24 interface=wg-isp2

# R-CAB2
/system identity set name=R-CAB2
/ip dhcp-client remove [find]
/ip address
add address=10.1.2.2/30 interface=ether1
add address=10.2.2.2/30 interface=ether2
add address=192.168.20.1/24 interface=ether3
/ip route
add dst-address=10.1.0.0/16 gateway=10.1.2.1
add dst-address=10.2.0.0/16 gateway=10.2.2.1
/interface wireguard
add name=wg-isp1 listen-port=13231
add name=wg-isp2 listen-port=13232
/ip address
add address=172.16.1.3/24 interface=wg-isp1
add address=172.16.2.3/24 interface=wg-isp2

3. Peer dan failover

# R-PUSAT
/interface wireguard peers
add interface=wg-isp1 public-key="<CAB1-wg-isp1>" allowed-address=172.16.1.2/32,192.168.10.0/24
add interface=wg-isp1 public-key="<CAB2-wg-isp1>" allowed-address=172.16.1.3/32,192.168.20.0/24
add interface=wg-isp2 public-key="<CAB1-wg-isp2>" allowed-address=172.16.2.2/32,192.168.10.0/24
add interface=wg-isp2 public-key="<CAB2-wg-isp2>" allowed-address=172.16.2.3/32,192.168.20.0/24
/ip route
add dst-address=192.168.10.0/24 gateway=172.16.1.2 distance=1 check-gateway=ping
add dst-address=192.168.10.0/24 gateway=172.16.2.2 distance=2 check-gateway=ping
add dst-address=192.168.20.0/24 gateway=172.16.1.3 distance=1 check-gateway=ping
add dst-address=192.168.20.0/24 gateway=172.16.2.3 distance=2 check-gateway=ping

# R-CAB1 dan R-CAB2 (perintah sama, public-key tetap milik PUSAT)
/interface wireguard peers
add interface=wg-isp1 public-key="<PUSAT-wg-isp1>" endpoint-address=10.1.0.2 endpoint-port=13231 allowed-address=172.16.1.1/32,192.168.100.0/24 persistent-keepalive=10s
add interface=wg-isp2 public-key="<PUSAT-wg-isp2>" endpoint-address=10.2.0.2 endpoint-port=13232 allowed-address=172.16.2.1/32,192.168.100.0/24 persistent-keepalive=10s
/ip route
add dst-address=192.168.100.0/24 gateway=172.16.1.1 distance=1 check-gateway=ping
add dst-address=192.168.100.0/24 gateway=172.16.2.1 distance=2 check-gateway=ping

4. VPCS
# Server-POS
ip 192.168.100.10/24 192.168.100.1
# Kasir-1
ip 192.168.10.10/24 192.168.10.1
# Kasir-2
ip 192.168.20.10/24 192.168.20.1
