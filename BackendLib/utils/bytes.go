package utils

// PutUint24 Puts 3-byte integer value (LittleEndian format)
func PutUint24(b []byte, v int) {
	b[0] = byte(v)
	b[1] = byte(v >> 8)
	b[2] = byte(v >> 16)
}

// GetUint24 Gets 3-byte integer value (LittleEndian format)
func GetUint24(b []byte) int {
	return int(b[0]) | int(b[1])<<8 | int(b[2])<<16
}
