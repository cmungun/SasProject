filename probly temp;

/* sample rows standing in for the downloaded time-series CSV */
data _null_;
  file probly;
  put 'Province/State,Country/Region,Lat,Long,Date,Confirmed,Recovered,Deaths';
  put 'Quebec,Canada,0,0,2020-02-28,1,0,0';
  put 'Quebec,Canada,0,0,2020-02-29,2,0,0';
  put 'Quebec,Canada,0,0,2020-03-01,4,0,0';
  put 'Ontario,Canada,0,0,2020-02-26,1,0,0';
  put 'Ontario,Canada,0,0,2020-02-27,3,0,0';
  put 'Ontario,Canada,0,0,2020-02-28,8,0,0';
  put 'British Columbia,Canada,0,0,2020-01-29,1,0,0';
  put 'British Columbia,Canada,0,0,2020-01-30,1,0,0';
  put 'British Columbia,Canada,0,0,2020-01-31,2,0,0';
  put ',France,0,0,2020-01-24,1,0,0';
  put ',France,0,0,2020-01-25,2,0,0';
  put ',France,0,0,2020-01-26,5,0,0';
  put ',Italy,0,0,2020-01-31,1,0,0';
  put ',Italy,0,0,2020-02-01,4,0,0';
  put ',Italy,0,0,2020-02-02,9,0,0';
  put 'New South Wales,Australia,0,0,2020-01-25,1,0,0';
  put 'New South Wales,Australia,0,0,2020-01-26,2,0,0';
  put 'New South Wales,Australia,0,0,2020-01-27,3,0,0';
run;

options validvarname=any;

proc import
  file=probly
  out=probly replace
  dbms=csv;
run;

/*First cases of corona around the world first observed*/

proc sort data=probly out=sorted;
/*  by country;*/
/* by province;*/
/*   by descending date_confirmation ;*/
where 
 Confirmed=1;
by  Date;
/*/*by 'Country/Region'n;*/*/
by 'Province/State'n;

run;



proc sql;
create table want as
select a.*
from sorted a, (select 'Country/Region'n,'Province/State'n,Confirmed as _regimen  from sorted group by 'Province/State'n having date=max(date)) b 
where a.'Province/State'n = b.'Province/State'n
group by a.'Country/Region'n ,a.'Province/State'n
/*,Confirmed,_regimen */
having date=min(date) 
and _regimen=Confirmed;
;

quit;


PROC SGPLOT Data = want;
    scatter x = Date   y = 'Country/Region'n;
	refline 'Country/Region'n /axis= y;
	refline Date /axis= x;
/*	group= 'Country/Region'n, 'Province/State'n */
/*	groupdisplay=cluster lineattrs=(color=black);*/
    title "First Case in various Countrues";
run;



/*First case in quebec only*/


proc sort data=probly out=sorted;
/*  by country;*/
/* by province;*/
/*   by descending date_confirmation ;*/
where 
'Country/Region'n ='Canada' and 
 Confirmed=1;
by  Date;
/*/*by 'Country/Region'n;*/*/
by 'Province/State'n;


proc sql;
create table wantQc as
select a.*
from sorted a, (select 'Country/Region'n,'Province/State'n,Confirmed as _regimen  from sorted group by 'Province/State'n having date=max(date)) b 
where a.'Province/State'n = b.'Province/State'n
group by a.'Country/Region'n ,a.'Province/State'n
/*,Confirmed,_regimen */
having date=min(date) 
and _regimen=Confirmed;
;

quit;


PROC SGPLOT Data = wantQc;
    scatter x = Date   y = 'Province/State'n;
	refline 'Province/State'n /axis= y;
	refline Date /axis= x;
/*	group= 'Country/Region'n, 'Province/State'n */
/*	groupdisplay=cluster lineattrs=(color=black);*/
    title "First Case in Canada Provinces";
run;
