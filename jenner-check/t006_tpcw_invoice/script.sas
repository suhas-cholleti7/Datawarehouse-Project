/* Adapted from SAS Files/TPCWinvoice_Code.sas for the Jenner compatibility
   bundle: the libname is redirected to the current directory and the
   infile/outfile paths (originally SAS Studio paths under
   /folders/myfolders/Lab3/...) are replaced with an inline DATALINES block
   built from the column shapes in this repo's own cleaned output CSV. The
   date/fiscal-quarter and lag-fill logic below is otherwise unchanged from
   the source script. */

* Setup the library;
libname MyLab3 '.';

* Reading the input file and setting the size for the character fields;
data MyLab3.TPCWinvoice;
	infile datalines dsd delimiter=',';
	informat salesDate $50.;
	input invoiceid $ custID $ prodID $ salesDate $ amt $ qty $ discounted $;
	datalines;
1,28,81,12/31/08,151,102,0
2,28,7,12/31/09,294,38,
3,10,79,05/24/07,139,189,0
4,10,18,05/24/06,189,192,
;
	run;


* Modifying and cleaning - Sale Date Formatting;
data MyLab3.TPCWinvoice;
	set MyLab3.TPCWinvoice;
	if find(salesDate, "-") ge 1 and length(salesDate) > 10 then
		do;
			temp = scan(salesDate, 3, '-');
			qty = substr(temp, 3, 3);
			cal_month = scan(salesDate, 2, "-");
			cal_day = scan(salesDate, 1, "-");
			cal_year = put(input(substr(scan(salesDate, 3, "-"), 1, 2), best12.), 2.);
		end;
	else if find(salesDate, "/") ge 1 then
		do;
			cal_month = scan(salesDate, 1, "/");
			cal_day = scan(salesDate, 2, "/");
			cal_year = put(input(scan(salesDate, 3, "/"), best12.), 2.);
		end;
	else if find(salesDate, "-") ge 1 and length(salesDate) < 10 then
		do;
			cal_day = scan(salesDate, 1, "-");
			cal_month = scan(salesDate, 2, "-");
			cal_year = put(input(scan(salesDate, 3, "-"), best12.), 2.);
		end;

	if strip(cal_month) in ("1", "2", "3", "01", "02", "03") then cal_quarter = "1";
	if strip(cal_month) in ("4", "5", "6", "04", "05", "06") then cal_quarter = "2";
	if strip(cal_month) in ("7", "8", "9", "07", "08", "09") then cal_quarter = "3";
	if strip(cal_month) in ("10", "11", "12") then cal_quarter = "4";

	if strip(cal_month) in ("5", "6", "7", "05", "06", "07") then fiscal_quarter = "1";
	if strip(cal_month) in ("8", "9", "10", "08", "09") then fiscal_quarter = "2";
	if strip(cal_month) in ("11", "12", "1", "01") then fiscal_quarter = "3";
	if strip(cal_month) in ("2", "3", "4", "02", "03", "04") then fiscal_quarter = "4";

	if strip(cal_month) in ("1", "2", "3", "4", "01", "02", "03", "04") then
		do;
			fiscal_year = input(cal_year, best12.) - 1;
			format fiscal_year z2.;
		end;

	else fiscal_year = cal_year;

	visit = cats(strip(cal_month), "/", strip(cal_day), "/", strip(cal_year));
	if custID = "custID" then delete;
	drop temp;
	drop salesDate;
	drop visit;
	run;

* Modifying and cleaning - Customer_ID;
data MyLab3.TPCWinvoice;
	set MyLab3.TPCWinvoice;
	firstChar = substr(custID, 1, 1);
	if firstChar = '-' then custID = substr(custID, 2, length(custID)-1);
	drop firstChar;
	run;

data MyLab3.TPCWinvoice;
	set MyLab3.TPCWinvoice;
	previous_invoiceid=lag1(invoiceid);
	previous_discounted = lag1(discounted);
	if missing(discounted) and invoiceid = previous_invoiceid then
		do;
			discounted = previous_discounted;
		end;
	drop previous_invoiceid;
	drop previous_discounted;
	run;

* Print list of TPCWinvoice;
proc print data=MyLab3.TPCWinvoice (obs=40);
	title 'List of TPCWinvoice';
	run;

* Export the clean data to a .csv file;
proc export data=MyLab3.TPCWInvoice outfile='TPCWinvoice_Clean.csv' dbms=dlm replace;
	delimiter=',';
	run;
