import math,random
r=random.Random(42);old_steps=new_steps=0
for i in range(20000):
 origin=[r.uniform(-3,3) for _ in range(3)];ray=[r.uniform(-3,3) for _ in range(3)];surface=r.uniform(0,800)
 start=r.uniform(2,200);end=start+r.uniform(1,1000);step=(end-start)/26;t=end-r.random()*step
 a=sum(x*x for x in ray);b=sum(x*y for x,y in zip(origin,ray));c=sum(x*x for x in origin)-surface*surface
 disc=b*b-a*c
 def visible(t):return sum((x+y*t)**2 for x,y in zip(origin,ray))<=surface*surface
 before=[];q=t
 while q>start:
  old_steps+=1
  if visible(q):before.append(q)
  q-=step
 if disc<0 or a<1e-12:after=[]
 else:
  exitT=(-b+math.sqrt(max(disc,0)))/a
  if t>exitT:t-=max(0,min(math.ceil((t-exitT)/step),math.ceil((t-start)/step)))*step
  after=[]
  while t>start:
   new_steps+=1
   if visible(t):after.append(t)
   t-=step
 assert len(before)==len(after) and all(abs(x-y)<1e-7 for x,y in zip(before,after))
print('PASS 20000 randomized rays: visible cloud samples unchanged; loop iterations',old_steps,'->',new_steps)
