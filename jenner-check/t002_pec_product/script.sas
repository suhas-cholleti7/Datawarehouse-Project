/* Adapted from SAS Files/PECproduct_Code.sas for the Jenner compatibility
   bundle: the libname is redirected to the current directory and the
   infile/outfile paths (originally SAS Studio paths under
   /folders/myfolders/Lab3/...) are replaced with an inline DATALINES block
   built from the column shapes in this repo's own cleaned output CSV,
   re-packed into the raw script's semicolon-in-one-field shape. The
   cleaning logic below is otherwise unchanged from the source script. */

* Setup the library;
libname MyLab3 '.';

* Reading the input file and setting the size for the character fields;
data MyLab3.PECProduct;
	infile datalines dsd delimiter=';';
	informat product $150.;
	informat prodDescription $90.;
	informat supplierName $40.;
	input product $;
	datalines;
"1;Enumerator Polishing Equip;164.97;142.53;120.10;PEC;3"
"2;Planetesimal Manufacturing Equip;347.28;307;280.55;PEC;2"
"3;Tailor Jacks;509.78;429.74;399.66;TPC West;15"
"4;Miniaturizing Manufacturing Equip;456.24;379.59;350.10;PEC;2"
"5;Countersunk Fasteners;88.10;79.99;;PEC;33"
;
	run;

* Removing quotes;
data MyLab3.PECProduct;
	set MyLab3.PECProduct;
	array chars {*} _character_;
	do _n_ = 1 to dim(chars);
		chars{_n_} = tranwrd(chars{_n_}, '"', '');
		chars{_n_} = strip(chars{_n_});
	end;
run;

* Cleaning Columns;
data MyLab3.PECProduct;
	set MyLab3.PECProduct;
	prodid = scan(product, 1, ";");
	prodDescription = scan(product, 2, ";");
	price1 = scan(product, 3, ";");
	price2 = scan(product, 4, ";");
	unitCost = scan(product, 5, ";");
	supplierName = scan(product, 6, ";");
	productTypeID = scan(product, 7, ";");
	if find(unitCost, ".") le 1 then
		do;
			productTypeID = unitCost;
			unitCost = "%sysfunc(byte(0))";
		end;
	if productTypeID = "33" then productTypeID = "3";
	if missing(supplierName) then supplierName = "PEC";
	drop product;
	prodDescription=tranwrd(prodDescription, 'Equipment', 'Equip');
	prodDescription=tranwrd(prodDescription, 'Equip', 'Equipment');
	run;


* Print list of PECProduct;
proc print data=MyLab3.PECProduct;
	title 'List of PECProduct';
	run;

* Export the clean data to a .csv file - PECProduct;
proc export data=MyLab3.PECProduct outfile='PECproduct_Clean.csv' dbms=dlm replace;
	delimiter=',';
	run;
