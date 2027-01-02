// how much of the sky a point of skin sees. in: n triangles, m points: binary; ./ao file rays reach
#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include <string.h>
typedef struct {float lo[3],hi[3]; int a,n;} Node; static Node *N; static int nn=0; static float *T,*C; static int *I,axis_; 
static int cmp(const void*a,const void*b){float x=C[*(int*)a*3+axis_],y=C[*(int*)b*3+axis_];return x<y?-1:x>y;}
static int build(int a,int n){int k=nn++;Node*q=N+k;for(int j=0;j<3;j++){q->lo[j]=1e9;q->hi[j]=-1e9;}for(int i=a;i<a+n;i++)for(int c=0;c<3;c++)for(int j=0;j<3;j++){float v=T[I[i]*9+c*3+j];if(v<q->lo[j])q->lo[j]=v;if(v>q->hi[j])q->hi[j]=v;}
 if(n<=4){q->a=a;q->n=n;return k;}int ax=0;for(int j=1;j<3;j++)if(q->hi[j]-q->lo[j]>q->hi[ax]-q->lo[ax])ax=j;axis_=ax;qsort(I+a,n,sizeof(int),cmp);build(a,n/2);int r=build(a+n/2,n-n/2);N[k].a=r;N[k].n=0;return k;}
static int hit(const float*o,const float*d,float reach){float iv[3];for(int j=0;j<3;j++)iv[j]=1.f/(fabsf(d[j])<1e-9f?1e-9f:d[j]);int st[64],s=0;st[s++]=0;while(s){int k=st[--s];Node*q=N+k;float t0=0,t1=reach;for(int j=0;j<3;j++){float a=(q->lo[j]-o[j])*iv[j],b=(q->hi[j]-o[j])*iv[j];if(a>b){float c=a;a=b;b=c;}if(a>t0)t0=a;if(b<t1)t1=b;}if(t0>t1)continue;
 if(q->n){for(int i=q->a;i<q->a+q->n;i++){float*t=T+I[i]*9;float e1[3],e2[3],p[3],s_[3],qv[3];for(int j=0;j<3;j++){e1[j]=t[3+j]-t[j];e2[j]=t[6+j]-t[j];s_[j]=o[j]-t[j];}p[0]=d[1]*e2[2]-d[2]*e2[1];p[1]=d[2]*e2[0]-d[0]*e2[2];p[2]=d[0]*e2[1]-d[1]*e2[0];float det=e1[0]*p[0]+e1[1]*p[1]+e1[2]*p[2];if(fabsf(det)<1e-14f)continue;float f=1/det,u=f*(s_[0]*p[0]+s_[1]*p[1]+s_[2]*p[2]);if(u<0||u>1)continue;qv[0]=s_[1]*e1[2]-s_[2]*e1[1];qv[1]=s_[2]*e1[0]-s_[0]*e1[2];qv[2]=s_[0]*e1[1]-s_[1]*e1[0];float v=f*(d[0]*qv[0]+d[1]*qv[1]+d[2]*qv[2]);if(v<0||u+v>1)continue;float r=f*(e2[0]*qv[0]+e2[1]*qv[1]+e2[2]*qv[2]);if(r>1e-5f&&r<reach)return 1;}}
 else{st[s++]=k+1;st[s++]=q->a;}}return 0;}
int main(int c,char**v){FILE*f=fopen(v[1],"rb");int h[2];fread(h,4,2,f);int n=h[0],m=h[1],R=atoi(v[2]);float reach=atof(v[3]);T=malloc(n*36);fread(T,36,n,f);float*P=malloc(m*24),*O=malloc(m*4);fread(P,24,m,f);fclose(f);C=malloc(n*12);I=malloc(n*4);N=malloc(sizeof(Node)*(2*n+2));for(int i=0;i<n;i++){I[i]=i;for(int j=0;j<3;j++)C[i*3+j]=(T[i*9+j]+T[i*9+3+j]+T[i*9+6+j])/3;}build(0,n);
#pragma omp parallel for schedule(dynamic,256)
 for(int i=0;i<m;i++){float*p=P+i*6,*nr=p+3,t[3],b[3],o[3];float a[3]={fabsf(nr[0])<.8f?1.f:0.f,fabsf(nr[0])<.8f?0.f:1.f,0};t[0]=nr[1]*a[2]-nr[2]*a[1];t[1]=nr[2]*a[0]-nr[0]*a[2];t[2]=nr[0]*a[1]-nr[1]*a[0];float l=1/sqrtf(t[0]*t[0]+t[1]*t[1]+t[2]*t[2]+1e-12f);for(int j=0;j<3;j++){t[j]*=l;o[j]=p[j]+nr[j]*6e-4f;}b[0]=nr[1]*t[2]-nr[2]*t[1];b[1]=nr[2]*t[0]-nr[0]*t[2];b[2]=nr[0]*t[1]-nr[1]*t[0];int s=0;float rot=(i*.61803f-floorf(i*.61803f));
  for(int k=0;k<R;k++){float u=(k+.5f)/R,ph=6.28318f*(k*.61803f+rot),r=sqrtf(u),z=sqrtf(1-u),x=r*cosf(ph),y=r*sinf(ph),d[3];for(int j=0;j<3;j++)d[j]=t[j]*x+b[j]*y+nr[j]*z;s+=!hit(o,d,reach);}O[i]=(float)s/R;}
 f=fopen(v[4],"wb");fwrite(O,4,m,f);fclose(f);return 0;}
