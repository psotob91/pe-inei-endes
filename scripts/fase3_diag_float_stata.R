# Diagnóstico S3 (derived): el EE de TGF 2013 con las réplicas de R redondeadas a float32 frente al de Stata (que guarda las réplicas del jackknife en precisión simple).
# Uso: Rscript scripts/fase3_diag_float_stata.R (raíz del repo; requiere la bóveda y stata/out/tgf.csv).
suppressMessages({library(data.table);pkgload::load_all("r",quiet=TRUE)})
vault<-yaml::read_yaml("paths.local.yaml")$vault
f32<-function(x) readBin(writeBin(as.numeric(x),raw(),size=4),"numeric",n=length(x),size=4)
orig<-peineiendes:::.jk_rates
d<-fread("stata/out/tgf.csv"); s<-d[years=="2013"&grepl("none",variant)]
ys<-2013
jk<-suppressMessages(endes_ind_tgf(ys,vault,"jk1",b3_missing="exclude"))
# recompute reps via internal: patch by wrapping theta
e<-new.env(); 
body_se<-function(reps,est,k) sqrt((k-1)/k*colSums((reps-matrix(est,k,length(est),byrow=TRUE))^2))
st<-peineiendes:::.tgf_women(2013,vault,"exclude")
v<-peineiendes:::.design_1_vars(st,"women",NULL); dd<-peineiendes:::.design_3_weights(v,"none",NULL,NULL)
Ec<-paste0("E",3:9);Bc<-paste0("B",3:9);cols<-c(Ec,Bc)
X<-as.matrix(v$dt[,cols,with=FALSE])*dd$.w; Tc<-rowsum(X,dd$.psu,reorder=FALSE);k<-nrow(Tc);tot<-colSums(Tc)
th<-function(t)5*sum(t[Bc]/t[Ec])
est<-th(setNames(tot,cols))
R<-(matrix(tot,k,length(tot),byrow=TRUE)-Tc)*(k/(k-1)); colnames(R)<-cols
reps<-apply(R,1,function(r)th(setNames(r,cols)))
cat(sprintf("double:%.10f float-reps:%.10f stata:%.10f\n",body_se(matrix(reps),est,k),body_se(matrix(f32(reps)),est,k),s$se))
