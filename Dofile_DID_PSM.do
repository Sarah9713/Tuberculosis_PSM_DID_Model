**tbnet_170830
/* v15: icd code
gen icd=.
replace icd=0 if v15>="A15" & v15<"A16"
replace icd=1 if v15>="A16" & v15<"A17"
replace icd=2 if v15>="A17"
label variable icd "ICD code"
label define icd 0"Bacteriologically confrimed" 1"Not confirmed" 2"Extra pulmonary TB" 
label value icd icd 
*v16 dr code
gen dst=0
replace dst=1 if v16=="1"
replace dst=2 if v16=="2"
replace dst=3 if v16=="3"
label variable dst "DST profile"
label define dst 0"DS" 1"RR" 2"MDR" 3"XDR"
label value dst dst

recode dst (2=1)(3=1), gen(dr)
label variable dr "DST profile"
label define dr 0"DS" 1"RR/MDR" 
label value dr dr

*age group
egen age_g=cut(v2), at(0 5(5) 75 200) 
egen age_r=cut(v2), at(0 20(5) 75 200)
egen age_f=cut(v2), at(0 20(10) 75 200) 
*gender
destring v3, gen(gen)
label variable gen "Gender"
label define gen 1"Male" 2"Female"
label value gen gen 

* ID Number
destring v1, gen(idno)
label variable idno "existence of ID number"
label define idno 1"yes" 2"no"
label value idno idno

* Type of hospital
destring v8, gen(hos)
recode hos (1=2)(2=1)(3=1)(4=1)(5=1)(6=4)(7=5)(8=5)(9=3)(10=5)(11=5)(12=5), gen(hos_r)
label variable hos_r "Type of hospital"
label define hos_r 1"Public" 2"Primary hospital" 3"Secondary" 4"Tertiary" 5"Others"
label value hos_r hos_r

** Nationality
destring v4, gen(nat)
label variable nat "Nationality"
label define nat 1"ROK" 2"Undocumented" 3"Other nationality"
label value nat nat

**X-ray
destring xray, replace
recode xray (4=3)
label variable xray "Chest X-ray"
label define xray 1"TB suspecious" 2"Normal" 3"Others"
label value xray xray

**Smear
destring smear, gen(sme)
recode sme (4=3)(5=3)
label variable sme "Sputum smear"
label define sme 1"Positive" 2"Negative" 3"Unknown" 4"Not done" 5"On test"
label value sme sme

**Culture
destring cul, gen(cul1)
recode cul1 (4=3)(5=3)
rename cul CUL
rename cul1 cul
label variable cul "Sputum culture"
label define cul 1"Positive" 2"Negative" 3"Unknown" 4"Not done" 5"On test"
label value cul cul


** Number of transfrer
gen tr=.
replace tr=0 if totrep==1
replace tr=1 if totrep>=2
label variable tr "Number of transferred"
label define tr 0"Treated at 1 site" 1"At least 1 transfer"
label value tr tr 
* final results
destring fin_dec, gen(res)
label variable res "Treatment outcome" 
label define fin_dec 1"non-TB death" 2"TB death" 3"unknown1" 4"unknown2" 5"failure" 6"completion" 7"cured" 8"interruption"
label value res fin_dec
recode res (6=0) (7=0 "success")(1=1) (2=1 "all cause deaths") (8=3 "interruption") (5=4 "failure") (3=5)(4=5 "unknown"), gen(res_r)
recode res_r (0=0 "success") (1=1 "all cause deaths") (3=2)(4=2)(5=2 "unfavorable"), gen(res_g)
recode res_g (0=0 "success")(2=1 "unfavorable outcome"), gen(dep)
** Type of hospital
recode hos_r (1=1)(2=2)(3=2)(4=2)(5=2), gen(hos1)
recode hos1 (1=0)(2=1)
label variable hos1 "Type of Hospital"
label define hos1 0"Public" 1"Private"
label value hos1 hos1
recode hos (1=3)(2=1)(3=2)(4=1)(5=1)(6=3)(7=3)(8=3)(9=3)(10=3)(11=3)(12=3), gen(hos2)
label variable hos2 "Type of Hospital"
label define hos2 1"HC" 2"Public hospital" 3"Private"
label value hos2 hos2

** Recode hospital
destring hos_c, gen(ins_c)
label variable ins_c "Type of Institution"
label define ins_c 1"HC" 2"Hospital" 3"small hospital" 4"clinic"
label value ins_c ins_c 
recode ins_c (1=0 "HC")(2=1)(3=1)(4=1 "Private"), gen(ins)

destring hos_c_2, gen(ins_c_2)
label variable ins_c_2 "Type of Institution"
label define ins_c_2 1"HC" 2"Hospital" 3"small hospital" 4"clinic"
label value ins_c_2 ins_c_2 
recode ins_c_2 (1=0 "HC")(2=1)(3=1)(4=1 "Private"), gen(ins2)

*** Type of transfer
*** 0: HC-HC, 1:HC-Private, 2:Private-HC, 3"Private-Priavate" 4"No transfer-HC" 5"No transfer-private"
gen trans=.
replace trans=0 if ins==0 & ins2==0
replace trans=1 if ins==0 & ins2==1
replace trans=2 if ins==1 & ins2==0
replace trans=3 if ins==1 & ins2==1
replace trans=4 if tr==0 & ins==0
replace trans=5 if tr==0 & ins==1
label variable trans "Type of transfer"
label define trans 0"H-H" 1"H-P" 2"P-H" 3"P-P" 4"No, HC" 5"No, Private"
label value trans trans
save dofile as result_180726_SR*/

//180726
**outcomes
gen holding=0
replace holding=1 if res==3|res==4|res==8 // Lost to follow up
gen success=0
replace success=1 if res==7|res==6 // success
gen death=0
replace death=1 if res==1|res==2 // death
gen failed=0
replace failed=1 if res==5 // failure

recode nat 1=1 2=2 3=2, gen(nat1)
label define nat1 1"Korean" 2"others" // others=undocumented + foreigners
label value nat1 nat1


**Table1 demographic and clinical characteristics in public and private
preserve
keep if year==9
by ins, sort: tab gen
by ins, sort: tab age_f
by ins, sort: tab nat1
by ins, sort: tab tr
by ins, sort: tab xray
by ins, sort: tab sme
by ins, sort: tab cul
tab gen ins, chi2
tab age_f ins, chi2
tab nat1 ins, chi2
tab tr ins, chi2
tab xray ins, chi2
tab sme ins, chi2
tab cul ins, chi2
restore

preserve
keep if year==14
by ins, sort: tab gen
by ins, sort: tab age_f
by ins, sort: tab nat1
by ins, sort: tab tr
by ins, sort: tab xray
by ins, sort: tab sme
by ins, sort: tab cul
tab gen ins, chi2
tab age_f ins, chi2
tab nat1 ins, chi2
tab tr ins, chi2
tab xray ins, chi2
tab sme ins, chi2
tab cul ins, chi2
restore

**Table2 DID
recode nat1 (1=0)(2=1)
recode year 9=0 14=1
gen did=year*ins

*2-1 single DID
diff holding, t(ins) p(year)
diff success, t(ins) p(year)

*2-2 DID accounting for covariates
diff holding, t(ins) p(year) cov(age_f gen tr nat1 xray sme cul)
diff success, t(ins) p(year) cov(age_f gen tr nat1 xray sme cul)

*2-3 Kernal propensity score matching DID (Repeated Cross Section)
diff holding, t(ins) p(year) cov(age_f gen nat1 tr xray sme cul) kernel rcs
diff success, t(ins) p(year) cov(age_f gen nat1 tr xray sme cul) kernel rcs

*2-4 stratified by groups
*2-4(1) case holding
preserve
keep if gen==1
diff holding, t(ins) p(year)
diff holding, t(ins) p(year) cov(age_f nat1 tr xray sme cul)
diff holding, t(ins) p(year) cov(age_f nat1 tr xray sme cul) kernel rcs
restore
preserve
keep if gen==2
diff holding, t(ins) p(year)
diff holding, t(ins) p(year) cov(age_f nat1 tr xray sme cul)
diff holding, t(ins) p(year) cov(age_f nat1 tr xray sme cul) kernel rcs
restore
preserve
keep if age_f==0
diff holding, t(ins) p(year)
diff holding, t(ins) p(year) cov(gen nat1 tr xray sme cul)
diff holding, t(ins) p(year) cov(gen nat1 tr xray sme cul) kernel rcs
restore
preserve
keep if age_f==20
diff holding, t(ins) p(year)
diff holding, t(ins) p(year) cov(gen nat1 tr xray sme cul)
diff holding, t(ins) p(year) cov(gen nat1 tr xray sme cul) kernel rcs
restore
preserve
keep if age_f==30
diff holding, t(ins) p(year)
diff holding, t(ins) p(year) cov(gen nat1 tr xray sme cul)
diff holding, t(ins) p(year) cov(gen nat1 tr xray sme cul) kernel rcs
restore
preserve
keep if age_f==40
diff holding, t(ins) p(year)
diff holding, t(ins) p(year) cov(gen nat1 tr xray sme cul)
diff holding, t(ins) p(year) cov(gen nat1 tr xray sme cul) kernel rcs
restore
preserve
keep if age_f==50
diff holding, t(ins) p(year)
diff holding, t(ins) p(year) cov(gen nat1 tr xray sme cul)
diff holding, t(ins) p(year) cov(gen nat1 tr xray sme cul) kernel rcs
restore
preserve
keep if age_f==60
diff holding, t(ins) p(year)
diff holding, t(ins) p(year) cov(gen nat1 tr xray sme cul)
diff holding, t(ins) p(year) cov(gen nat1 tr xray sme cul) kernel rcs
restore
preserve
keep if age_f==70
diff holding, t(ins) p(year)
diff holding, t(ins) p(year) cov(gen nat1 tr xray sme cul)
diff holding, t(ins) p(year) cov(gen nat1 tr xray sme cul) kernel rcs
restore

preserve
keep if nat1==0
diff holding, t(ins) p(year)
diff holding, t(ins) p(year) cov(age_f gen tr xray sme cul)
diff holding, t(ins) p(year) cov(age_f gen tr xray sme cul) kernel rcs
restore
preserve
keep if nat1==1
diff holding, t(ins) p(year)
diff holding, t(ins) p(year) cov(age_f gen tr xray sme cul)
diff holding, t(ins) p(year) cov(age_f gen tr xray sme cul) kernel rcs
restore
preserve
keep if tr==0
diff holding, t(ins) p(year)
diff holding, t(ins) p(year) cov(age_f gen nat1 xray sme cul)
diff holding, t(ins) p(year) cov(age_f gen nat1 xray sme cul) kernel rcs
restore
preserve
keep if tr==1
diff holding, t(ins) p(year)
diff holding, t(ins) p(year) cov(age_f gen nat1 xray sme cul)
diff holding, t(ins) p(year) cov(age_f gen nat1 xray sme cul) kernel rcs
restore
preserve
keep if xray==1
diff holding, t(ins) p(year)
diff holding, t(ins) p(year) cov(age_f gen nat1 tr sme cul)
diff holding, t(ins) p(year) cov(age_f gen nat1 tr sme cul) kernel rcs
restore
preserve
keep if xray==2
diff holding, t(ins) p(year)
diff holding, t(ins) p(year) cov(age_f gen nat1 tr sme cul)
diff holding, t(ins) p(year) cov(age_f gen nat1 tr sme cul) kernel rcs
restore
preserve
keep if xray==3
diff holding, t(ins) p(year)
diff holding, t(ins) p(year) cov(age_f gen nat1 tr sme cul)
diff holding, t(ins) p(year) cov(age_f gen nat1 tr sme cul) kernel rcs
restore
preserve
keep if sme==1
diff holding, t(ins) p(year)
diff holding, t(ins) p(year) cov(age_f gen nat1 tr xray cul)
diff holding, t(ins) p(year) cov(age_f gen nat1 tr xray cul) kernel rcs
restore
preserve
keep if sme==2
diff holding, t(ins) p(year)
diff holding, t(ins) p(year) cov(age_f gen nat1 tr xray cul)
diff holding, t(ins) p(year) cov(age_f gen nat1 tr xray cul) kernel rcs
restore
preserve
keep if sme==3
diff holding, t(ins) p(year)
diff holding, t(ins) p(year) cov(age_f gen nat1 tr xray cul)
diff holding, t(ins) p(year) cov(age_f gen nat1 tr xray cul) kernel rcs
restore
preserve
keep if cul==1
diff holding, t(ins) p(year)
diff holding, t(ins) p(year) cov(age_f gen nat1 tr xray sme)
diff holding, t(ins) p(year) cov(age_f gen nat1 tr xray sme) kernel rcs
restore
preserve
keep if cul==2
diff holding, t(ins) p(year)
diff holding, t(ins) p(year) cov(age_f gen nat1 tr xray sme)
diff holding, t(ins) p(year) cov(age_f gen nat1 tr xray sme) kernel rcs
restore
preserve
keep if cul==3
diff holding, t(ins) p(year)
diff holding, t(ins) p(year) cov(age_f gen nat1 tr xray sme)
diff holding, t(ins) p(year) cov(age_f gen nat1 tr xray sme) kernel rcs
restore

*2-4(2) treatment success
preserve
keep if gen==1
diff success, t(ins) p(year)
diff success, t(ins) p(year) cov(age_f nat1 tr xray sme cul)
diff success, t(ins) p(year) cov(age_f nat1 tr xray sme cul) kernel rcs
restore
preserve
keep if gen==2
diff success, t(ins) p(year)
diff success, t(ins) p(year) cov(age_f nat1 tr xray sme cul)
diff success, t(ins) p(year) cov(age_f nat1 tr xray sme cul) kernel rcs
restore
preserve
keep if age_f==0
diff success, t(ins) p(year)
diff success, t(ins) p(year) cov(gen nat1 tr xray sme cul)
diff success, t(ins) p(year) cov(gen nat1 tr xray sme cul) kernel rcs
restore
preserve
keep if age_f==20
diff success, t(ins) p(year)
diff success, t(ins) p(year) cov(gen nat1 tr xray sme cul)
diff success, t(ins) p(year) cov(gen nat1 tr xray sme cul) kernel rcs
restore
preserve
keep if age_f==30
diff success, t(ins) p(year)
diff success, t(ins) p(year) cov(gen nat1 tr xray sme cul)
diff success, t(ins) p(year) cov(gen nat1 tr xray sme cul) kernel rcs
restore
preserve
keep if age_f==40
diff success, t(ins) p(year)
diff success, t(ins) p(year) cov(gen nat1 tr xray sme cul)
diff success, t(ins) p(year) cov(gen nat1 tr xray sme cul) kernel rcs
restore
preserve
keep if age_f==50
diff success, t(ins) p(year)
diff success, t(ins) p(year) cov(gen nat1 tr xray sme cul)
diff success, t(ins) p(year) cov(gen nat1 tr xray sme cul) kernel rcs
restore
preserve
keep if age_f==60
diff success, t(ins) p(year)
diff success, t(ins) p(year) cov(gen nat1 tr xray sme cul)
diff success, t(ins) p(year) cov(gen nat1 tr xray sme cul) kernel rcs
restore
preserve
keep if age_f==70
diff success, t(ins) p(year)
diff success, t(ins) p(year) cov(gen nat1 tr xray sme cul)
diff success, t(ins) p(year) cov(gen nat1 tr xray sme cul) kernel rcs
restore

preserve
keep if nat1==0
diff success, t(ins) p(year)
diff success, t(ins) p(year) cov(age_f gen tr xray sme cul)
diff success, t(ins) p(year) cov(age_f gen tr xray sme cul) kernel rcs
restore
preserve
keep if nat1==1
diff success, t(ins) p(year)
diff success, t(ins) p(year) cov(age_f gen tr xray sme cul)
diff success, t(ins) p(year) cov(age_f gen tr xray sme cul) kernel rcs
restore
preserve
keep if tr==0
diff success, t(ins) p(year)
diff success, t(ins) p(year) cov(age_f gen nat1 xray sme cul)
diff success, t(ins) p(year) cov(age_f gen nat1 xray sme cul) kernel rcs
restore
preserve
keep if tr==1
diff success, t(ins) p(year)
diff success, t(ins) p(year) cov(age_f gen nat1 xray sme cul)
diff success, t(ins) p(year) cov(age_f gen nat1 xray sme cul) kernel rcs
restore
preserve
keep if xray==1
diff success, t(ins) p(year)
diff success, t(ins) p(year) cov(age_f gen nat1 tr sme cul)
diff success, t(ins) p(year) cov(age_f gen nat1 tr sme cul) kernel rcs
restore
preserve
keep if xray==2
diff success, t(ins) p(year)
diff success, t(ins) p(year) cov(age_f gen nat1 tr sme cul)
diff success, t(ins) p(year) cov(age_f gen nat1 tr sme cul) kernel rcs
restore
preserve
keep if xray==3
diff success, t(ins) p(year)
diff success, t(ins) p(year) cov(age_f gen nat1 tr sme cul)
diff success, t(ins) p(year) cov(age_f gen nat1 tr sme cul) kernel rcs
restore
preserve
keep if sme==1
diff success, t(ins) p(year)
diff success, t(ins) p(year) cov(age_f gen nat1 tr xray cul)
diff success, t(ins) p(year) cov(age_f gen nat1 tr xray cul) kernel rcs
restore
preserve
keep if sme==2
diff success, t(ins) p(year)
diff success, t(ins) p(year) cov(age_f gen nat1 tr xray cul)
diff success, t(ins) p(year) cov(age_f gen nat1 tr xray cul) kernel rcs
restore
preserve
keep if sme==3
diff success, t(ins) p(year)
diff success, t(ins) p(year) cov(age_f gen nat1 tr xray cul)
diff success, t(ins) p(year) cov(age_f gen nat1 tr xray cul) kernel rcs
restore
preserve
keep if cul==1
diff success, t(ins) p(year)
diff success, t(ins) p(year) cov(age_f gen nat1 tr xray sme)
diff success, t(ins) p(year) cov(age_f gen nat1 tr xray sme) kernel rcs
restore
preserve
keep if cul==2
diff success, t(ins) p(year)
diff success, t(ins) p(year) cov(age_f gen nat1 tr xray sme)
diff success, t(ins) p(year) cov(age_f gen nat1 tr xray sme) kernel rcs
restore
preserve
keep if cul==3
diff success, t(ins) p(year)
diff success, t(ins) p(year) cov(age_f gen nat1 tr xray sme)
diff success, t(ins) p(year) cov(age_f gen nat1 tr xray sme) kernel rcs
restore


**Table3 Logistic regression
*Table3-1 holding in public
preserve
keep if ins==0
by year, sort: logit holding b2.gen, or
by year, sort: logit holding i.age_f, or
by year, sort: logit holding nat1, or
by year, sort: logit holding tr, or
by year, sort: logit holding b2.xray, or
by year, sort: logit holding b2.sme, or
by year, sort: logit holding b2.cul, or
by year, sort: logit holding b2.gen i.age_f nat1 tr b2.xray b2.sme b2.cul, or

*Table3-2 success in public
by year, sort: logit success gen, or
by year, sort: logit success b70.age_f, or
by year, sort: logit success b1.nat1, or
by year, sort: logit success b1.tr, or
by year, sort: logit success b2.xray, or
by year, sort: logit success b2.sme, or
by year, sort: logit success b2.cul, or
by year, sort: logit success gen b70.age_f b1.nat1 b1.tr b2.xray b2.sme b2.cul, or
restore

*Table3-1 holding in private
preserve
keep if ins==1
by year, sort: logit holding b2.gen, or
by year, sort: logit holding i.age_f, or
by year, sort: logit holding nat1, or
by year, sort: logit holding tr, or
by year, sort: logit holding b2.xray, or
by year, sort: logit holding b2.sme, or
by year, sort: logit holding b2.cul, or
by year, sort: logit holding b2.gen i.age_f nat1 tr b2.xray b2.sme b2.cul, or

*Table3-2 success in private
by year, sort: logit success gen, or
by year, sort: logit success b70.age_f, or
by year, sort: logit success b1.nat1, or
by year, sort: logit success b1.tr, or
by year, sort: logit success b2.xray, or
by year, sort: logit success b2.sme, or
by year, sort: logit success b2.cul, or
by year, sort: logit success gen b70.age_f b1.nat1 b1.tr b2.xray b2.sme b2.cul, or
restore

***LTF rate Changes from 2009-2014
count if tr==0&ins2==0
count if tr==0&ins2==1
preserve
keep if tr==0
by ins, sort: tab year holding, col row chi
restore

preserve
keep if tr==1
by ins2, sort: tab year holding, col row chi
restore

***characteristics of patients with transfer out
preserve
keep if tr==1 & ins==0
by year, sort: tab gen
by year, sort: tab age_f
by year, sort: tab nat1
by year, sort: tab tr
by year, sort: tab xray
by year, sort: tab sme
by year, sort: tab cul
tab gen year, chi2
tab age_f year, chi2
tab nat1 year, chi2
tab tr year, chi2
tab xray year, chi2
tab sme year, chi2
tab cul year, chi2
restore

preserve
keep if tr==1 & ins==1
by year, sort: tab gen
by year, sort: tab age_f
by year, sort: tab nat1
by year, sort: tab tr
by year, sort: tab xray
by year, sort: tab sme
by year, sort: tab cul
tab gen year, chi2
tab age_f year, chi2
tab nat1 year, chi2
tab tr year, chi2
tab xray year, chi2
tab sme year, chi2
tab cul year, chi2
restore
