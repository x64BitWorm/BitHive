package network

import (
	"net"
	"strings"

	"github.com/wlynxg/anet"
)

func GetWiFiMAC() (string, error) {
	result := strings.Builder{}
	result.WriteString("out -\n")

	addrs, err := anet.InterfaceAddrs()
	if err != nil {
		return "", err
	}

	for _, addr := range addrs {
		if ipnet, ok := addr.(*net.IPNet); ok && !ipnet.IP.IsLoopback() {
			if ipnet.IP.To4() != nil {
				// Return the MAC address if this is likely the active Wi-Fi interface
				//return iface.HardwareAddr.String(), nil
				result.WriteString(ipnet.Mask.String() + " " + ipnet.IP.String() + "\n")
			}
		}
	}

	return result.String(), nil
}
