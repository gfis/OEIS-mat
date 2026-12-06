#!make

# makefile for contrib/sp - Simon Plouffe
# 2026-11-30, Georg Fischer
#
GITS=../../..
DBAT=java -jar $(GITS)/dbat/dist/dbat-lite.jar -e UTF-8 -c worddb
COMMON=$(GITS)/OEIS-mat/common
LITE=$(GITS)/joeis-lite
FISCHER=$(LITE)/internal/fischer
HERE=../contrib/sp

nothing:
	echo call individual targets
all: nyi uniq tab sel
#----
download:
	wget https://plouffe.fr/articles/OEIS_conjectured_formulas.txt
	endirect OEIS_conjectured_formulas.txt > plouffe_conj.txt
#---
nyi: # extract the not yet implemented ones
	grep -P "^A" plouffe_conj.txt | grep -vP "^A000000|f\(x\)|Evaluated|Euler" \
	| perl -pe 's{ (\d\.)}{ 0$$1}; s{ }{\t}g; s{[\[\]]}{}g; ' \
	| sort \
	>        $@.tmp
	tail -n8 $@.tmp
	wc -l    $@.tmp
uniq: # take the ones with the higher probability
	sort -r  nyi.tmp | uniq -w7 | sort \
	| gawk -e '{ print $$1 "\t" $$4 "\t" $$3 }' \
	>        $@.tmp
	tail -n8 $@.tmp
	wc -l    $@.tmp
	cut -f2  $@.tmp | sort | uniq -c
tab: # store in table seq3
	grep -vP "a\(" uniq.tmp \
	>        $@.tmp
	cd $(COMMON) ; make seq3 LIST=$(HERE)/$@.tmp
sel: # add asinfo.offset1
	$(DBAT) "SELECT s.aseqno, 'plouffe_conj', i.offset1, 'x^' || i.offset1 || '*(' || s.info || ')' FROM seq3 s, asinfo i \
	    WHERE s.aseqno = i.aseqno \
	      ORDER BY 1" \
	>        $(FISCHER)/aman/plouffe_conj.man
	tail -n4 $(FISCHER)/aman/plouffe_conj.man
	wc -l    $(FISCHER)/aman/plouffe_conj.man
count:
	grep -v "A000000" OEIS* | grep -P "^A" > count_0.tmp
	cut -b1-7 count_0.tmp | sort| uniq | endirect > count_uniq.tmp
	grep -P "^A" count_uniq.tmp > count_nyi.tmp
	wc -l count*
noprog:
	# cd $(COMMON); make seq LIST=$(FISCHER)/plouffe_conj.pass.log
	$(DBAT) "SELECT s.aseqno, 'noprog', i.offset1, n.name FROM seq s, asinfo i, asname n \
	    WHERE s.aseqno = i.aseqno \
	      AND i.aseqno = n.aseqno \
	      AND i.termno > 16 \
	      AND (LENGTH(i.program) <= 0 OR i.program = 'F') \
	      ORDER BY 1" \
	>        $@.tmp
	tail -n4 $@.tmp
	wc -l    $@.tmp
#
