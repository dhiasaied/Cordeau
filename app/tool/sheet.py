"""Joins rendered screens side by side: sheet.py out.png a.png b.png ..."""
import sys
from PIL import Image
ims=[Image.open(f).convert('RGB') for f in sys.argv[2:]]
h=max(i.height for i in ims); w=sum(i.width+14 for i in ims)
o=Image.new('RGB',(w,h),'#888'); x=0
for i in ims: o.paste(i,(x,0)); x+=i.width+14
o.save(sys.argv[1])
