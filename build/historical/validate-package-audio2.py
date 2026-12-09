from pathlib import Path
import json,struct,subprocess,re
p=Path('/job/packaging/payload-audio2');raw=Path('/job/artifacts-audio2/Image').read_bytes();wrapped=(p/'Image').read_bytes()
assert wrapped[0x180000:]==raw and wrapped[56:60]==b'ARMd'
assert struct.unpack_from('<Q',wrapped,8)[0]==0x80000
release=(p/'kernel.release').read_text().strip();assert release=='6.18.54-f50audio2'
mods=list((p/'modules').glob('*.ko'));assert mods
names={}
for m in mods:
 v=subprocess.check_output(['modinfo','-F','vermagic',str(m)],text=True).strip();assert v.split()[0]==release,(m,v)
 name=subprocess.check_output(['modinfo','-F','name',str(m)],text=True).strip();assert name not in names,(name,m,names.get(name));names[name]=m.name
cpio=subprocess.check_output(['lz4','-dc',str(p/'ramdisk-generic.lz4')]);entries={};pos=0
while pos+110<=len(cpio):
 h=cpio[pos:pos+110];assert h[:6]==b'070701'
 sz=int(h[54:62],16);ns=int(h[94:102],16)
 name=cpio[pos+110:pos+110+ns-1].decode();pos=(pos+110+ns+3)&~3
 data=cpio[pos:pos+sz];pos=(pos+sz+3)&~3
 if name=='TRAILER!!!':break
 entries[name]=data
for line in Path('/job/sources/kanoqwq/upstream/module-order.txt').read_text().split():
 assert entries['linux-modules/'+line]==(p/'modules'/line).read_bytes()
assert entries['init']==Path('/job/sources/kanoqwq/boot/init').read_bytes()
assert b'f50audio2' in raw
assert 'CONFIG_SND_DYNAMIC_MINORS=y' in (p/'kernel.config').read_text()
assert (p/'devices').read_text().split()==['f50']
report={'status':'offline_bundle_checks_passed','kernel_release':release,'module_count':len(mods),'initramfs_module_count':len([k for k in entries if k.startswith('linux-modules/')]),'wrapped_kernel_bytes':len(wrapped),'generic_ramdisk_bytes':(p/'ramdisk-generic.lz4').stat().st_size,'runtime_tested':False,'flashed':False}
Path('/job/release/f50audio2/validation.json').write_text(json.dumps(report,indent=2)+'\n');print(json.dumps(report,indent=2))
