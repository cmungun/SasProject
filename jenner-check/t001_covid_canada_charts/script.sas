
libname libraryy "."; *golbal stat; 
filename probly temp;

/* sample rows standing in for the downloaded time-series CSV */
data _null_;
  file probly;
  put 'Province/State,Country/Region,Lat,Long,Date,Confirmed,Recovered,Deaths';
  put 'Quebec,Canada,52.9,-73.5,2020-03-01,1,0,0';
  put 'Quebec,Canada,52.9,-73.5,2020-03-02,2,0,0';
  put 'Quebec,Canada,52.9,-73.5,2020-03-03,4,0,0';
  put 'Quebec,Canada,52.9,-73.5,2020-03-04,7,0,0';
  put 'Quebec,Canada,52.9,-73.5,2020-03-05,11,1,0';
  put 'Ontario,Canada,51.3,-85.3,2020-03-01,3,0,0';
  put 'Ontario,Canada,51.3,-85.3,2020-03-02,5,0,0';
  put 'Ontario,Canada,51.3,-85.3,2020-03-03,9,0,0';
  put 'Ontario,Canada,51.3,-85.3,2020-03-04,12,1,0';
  put 'Ontario,Canada,51.3,-85.3,2020-03-05,20,1,1';
  put ',France,46.2,2.2,2020-03-01,2,0,0';
  put ',France,46.2,2.2,2020-03-02,3,0,0';
run;

/* Tell SAS to allow "nonstandard" names */
options validvarname=any;

/* import to a SAS data set */

proc import
  file=probly
  out=probly replace
  dbms=csv;
run;


Data libraryy.dataset;
Set probly
(where=
	(
		'Country/Region'n = 'Canada' 

	)
);
Run;
Data libraryy.dataset;
Set libraryy.dataset;
 Zero = 0;
  logConfirmed = log(Confirmed);
 run;


 Data QuebecConfirmed;
Set libraryy.dataset(where=
	(
		'Country/Region'n = 'Canada' 
		and
	('Province/State'n ='Q'
		)
	)
	);
 Zero = 0;
 logConfirmed = log(Confirmed);
 
 run;


proc sgplot data=QuebecConfirmed;
  refline 1 1.5 2 / lineattrs=graphgridlines;
  highlow x=Date high=Confirmed low=Zero / type=bar  
  group='Province/State'n 
  groupdisplay=cluster lineattrs=(color=black);
  xaxis discreteorder=data display=(nolabel);
  yaxis label='Value (/ULN)' offsetmin=0;;
  run;

















title 'Corona Cases in Quebec';
footnote j=l 'Bar Chart on Discrete Axis';

ods graphics on /  /*Chart characteristics*/
      width=30 in
	  height=30 in
      outputfmt=gif
      imagemap=on
      imagename="MyBoxplot"
      border=off;

proc sgplot data=libraryy.dataset;
  refline 1 1.5 2 / lineattrs=graphgridlines;
  highlow x=Date high=Confirmed low=Zero / type=bar  
  group='Province/State'n 
  groupdisplay=cluster lineattrs=(color=black);
  xaxis discreteorder=data display=(nolabel);
  yaxis label='Value (/ULN)' offsetmin=0;;
  run;

proc print data=libraryy.dataset label ;

var Date 'Province/State'n Confirmed;
run;


/*All cases in Canada confirmed cases*/

title 'Corona Cases in Canadas provinces';
footnote j=l 'Bar Chart on Discrete Axis';

ods graphics on /  /*Chart characteristics*/
      width=10 in
	  height=10 in
      outputfmt=gif
      imagemap=on
     imagename="MyBoxplot"
 ;
 * border=off;


PROC SGPLOT data=libraryy.dataset;
 SERIES X = Date Y = Confirmed / LEGENDLABEL = 'Quebec' 
 group='Province/State'n 
 LINEATTRS = (THICKNESS = 2);
XAXIS TYPE = TIME;

run;




title 'Corona Cases in Canadas provinces in log';
footnote j=l 'Bar Chart on Dicrete Axis';

ods graphics on /  /*Chart characteristics*/
      width=10 in
	  height=10 in
      outputfmt=gif
      imagemap=on
     imagename="MyBoxplot"
 ;
 * border=off;


PROC SGPLOT data=libraryy.dataset;
 SERIES X = Date Y = logConfirmed / LEGENDLABEL = 'Quebec' 
 group='Province/State'n 
  LINEATTRS = (THICKNESS = 2);
XAXIS TYPE = TIME;

run;






