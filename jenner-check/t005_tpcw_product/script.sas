/* Adapted from SAS Files/TPCWProduct_Code.sas for the Jenner compatibility
   bundle: the libname is redirected to the current directory and the
   infile/outfile paths (originally SAS Studio paths under
   /folders/myfolders/Lab3/...) are replaced with an inline DATALINES block
   built from the column shapes in this repo's own cleaned output CSV. The
   cleaning logic below is otherwise unchanged from the source script. */

* Setup the library;
libname MyLab3 '.';

* Reading the input file and setting the size for the character fields;
data MyLab3.TPCWproduct;
	infile datalines dsd delimiter=';';
	informat productName $75.;
	informat supplierName $70.;
	informat supplierAttn $70.;
	informat supplierAddress $75.;
	informat supplierCity $30.;
	input productID $ productName $ price1 $ price2 $ unitCost $ supplierName $ supplierAttn $ supplierAddress $ supplierCity $ supplierZipcode $ productTypeID $;
	datalines;
56;Allis Polishing Equip;201.77;176.35;160.48;American General Ventures Inc.;Attn : Kimberly Yarborough;1616 Goggles Avenue;Sterling, KS;67579;3
72;Anthem Tray Supplies;134.92;112.39;109.02;Fedders Corporation;Attn : Virgil Hubert;7844 Carelessly Street;Overlook, WA;98366;8
5;Automobiles Fillers;283.83;227.63;218.52;American General Ventures Inc.;Attn : Kimberly Yarborough;1616 Goggles Avenue;Sterling, KS;67579;12
24;Bandage Manufacturing Equip;298.00;267.01;253.66;Sinclair Broadcast Group Incorporated;Attn : Carla Shelby;6037 Ecuadorian Street;Clinton, MI;49236;2
;
	run;

data MyLab3.TPCWproduct;
	set MyLab3.TPCWproduct;
	city=scan(supplierCity, 1, ',');
	state=scan(supplierCity, 2, ',');
	drop supplierCity;
	rename city=supplierCity
			state=supplierState;
	run;

* Removing semicolons;
data MyLab3.TPCWproduct;
	set MyLab3.TPCWproduct;
	array chars {*} _character_;
	do _n_ = 1 to dim(chars);
		chars{_n_} = tranwrd(chars{_n_}, '"', '');
		chars{_n_} = strip(chars{_n_});
	end;
	productID=input(productID, best12.);
	supplierAttn=tranwrd(supplierAttn, 'Attn : ', '');
	productName = tranwrd(productName, 'Equipment', 'Equip');
	productName = tranwrd(productName, 'Equip', 'Equipment');
	supplierName = tranwrd(supplierName, 'Inc.', 'Inc');
	supplierName = tranwrd(supplierName, 'Incorporated', 'Inc');
	supplierName = tranwrd(supplierName, 'Inc', 'Incorporated');
	supplierAddress = tranwrd(supplierAddress, 'Avenue', 'Ave');
	supplierAddress = tranwrd(supplierAddress, 'Ave', 'Avenue');
	supplierAddress = tranwrd(supplierAddress, 'Street', 'St');
	supplierAddress = tranwrd(supplierAddress, 'St', 'Street');
	run;

* Delete duplicates;
proc sort data=MyLab3.TPCWproduct nodupkey;
	by productName price1 price2 unitCost supplierName supplierAttn supplierAddress supplierCity supplierZipcode productTypeID;
	run;

* Print list of PECCustomers;
proc print data=MyLab3.TPCWproduct;
	title 'List of TPCWproduct';
	run;

* Export the clean data to a .csv file;
proc export data=MyLab3.TPCWproduct outfile='TPCWproduct_Clean.csv' dbms=dlm replace;
	delimiter=',';
	run;
