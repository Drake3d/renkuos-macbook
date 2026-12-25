import struct,sys
f=open(sys.argv[1],'r+b'); b=f.read(512); fi=struct.unpack('<H',b[48:50])[0]
f.seek(fi*512+492); f.write(struct.pack('<I',int(sys.argv[2])))
