Genome Project: Part 5a

## Authors: Sophie Goubert, Ashleen Akkal, Ivona Pujic, Noah Christe, Cassandra Raul

## Date: Nov 18, 2026
### Version control through GitHub

### How to Run:
### To run this script, save it as genomics_project_05a.sh and execute it in your terminal using Bash. You will need to have internet access to download the necessary files.
### This script should be run in the bash shell. 

### Purpose: To organize and download neceassry NCBI files for a genome analysis of three model fish.

### Part 5a: Positive Selection

```
Goals:
1. Give each protein and CDS file a meaningful name by renaming with Orthogroup Number and Gene ID
2. Create a nuceotide file for each single copy Orthogroup 
3. Make the names in the tree and protein alignments identical
4. Use MAFFT and PAL2NAL to create protein alignments for each Single Copy Orthogroup
```

For the selection analysis:

All gene names should be identical for all 15 species. 
Your selection analysis filtered out genes that did not appear in all 15 species, so per NCBI nomenclature, your resulting genes should all be conserved.


## **Step: Create Renaming Index**

To rename files, first an index must be created utilizing Orthogroup Number, human header, and Gene ID.

_Note: We are using homSap (human) headers only because these are the best annotated genes. We expect that any fish genes will be annotated in the homSap files._

The table will be made using the following code:

```
for FILE in /testing_genomics_project/analysis/orthofinder/OrthoFinder/Results_Oct29/Single_Copy_Orthologue_Sequences/*.fa
do

OG=$(basename ${FILE} | sed 's/.fa//g')
# This command will pull the Orthogroup name from your defined file (above)

HUMAN_ID=$(seqkit seq -n -i ${FILE} | grep 'homSap')
# This command will pull teh human header from inside each Orthogroup

GENE=$(grep -w "${HUMAN_ID}" homSap_headers_index.txt | grep -o 'gene=[^]]*' | sed 's/gene=//g')
# This command will pull the gene name from the headers index and remove the wording around the gene ID

printf /n "${OG}\t${HUMAN_ID}\t${GENE}"
# This command will print the three variables above in a three column table

done > og_gene_table.txt
# This command will print the three column tabke made above into a new text file
```

## **Step: Rename Files and Populate**

To rename the files with the information in the index created above, we will use a loop to connect the index to the headers of new files and populate the corrosponding files.

The code for this will be:

```
while read -r OG HEADER GENE; 
do 
#Create OG_HEADER.txt to read a OG header 
seqkit seq -n -i ${ORTHODIR}/OrthoFinder/Results_Oct29/Single_Copy_Orthologue_Sequences/${OG}.fa > ${ANALYSISDIR}/${OG}_HEADER.txt
#Rename OG.fna as OG_GENE.fna and save to selection_analysis directory
seqkit grep -f ${ANALYSISDIR}/${OG}_HEADER.txt ${ANALYSISDIR}/*_cds.fna >> ${ANALYSISDIR}/${OG}_${GENE}.fna

done < ${ANALYSISDIR}/og_gene_table.txt


```

_Note: This step will create the new files with meaningful names and then subsequently populate those files with the nucleotide sequences for later use._ 

_The file names for the protein and nuclotide sequences are now identical._



## **Step: Removal of Stop Codons**

To use the BUSTED software in protein alignment, stop codons must be removed from both protein and nucleotide files.

First, copy your original protein files for use, and keep your originals as back up.

Then run the following code to remove stop codons (TAA, TAG, and TGA): 
```

# Remove the * (stop codon) at the end of the PROTEIN sequence file

seqkit replace -s -p '\*$' -r '' ${YOUR_ORTHOFINDER_PROTEIN_SEQUENCE} > ${PROTEIN_WITHOUT_STOP_CODON_OUTPUT}

# CDS: remove the last 3 nucleotides if they correspond to a stop codon at the end  of each sequence
seqkit replace -s -p '(?i)(TAA|TAG|TGA)$' -r '' ${YOUR_NUCLEOTIDE_FILE_FROM_STEP_2a} > ${NUCLEOTIDE_WITHOUT_STOP_CODON_OUTPUT}.fasta
```

## **Step: Build Protein Alignments**

Building a protein alignment requires a reference so that each codon corrosponds to its correct amino acid.

_This will require the software PAL2NAL!_

Use the follwoing code for download as needed:
```
#Go to your btec_640 directory

cd ~/btec_640

git clone https://github.com/liaochenlanruo/PAL2NAL.git

cd PAL2NAL

chmod +x pal2nal.pl

```



To align proteins using PAL2NAL and MAFFT, use the following code:

```

PAL2NAL=/data/btec_640/PAL2NAL/pal2nal.pl


mafft --auto ${PROTEIN_WITHOUT_STOP_CODON_OUTPUT} > ${PROTEIN_ALIGNMENT_OUTPUT}.aln

#This command is done to run MAFFT

${PAL2NAL} ${PROTEIN_ALIGNMENT_OUTPUT}.aln ${NUCLEOTIDE_WITHOUT_STOP_CODON_OUTPUT}.fasta -output fasta > ${CODON_ALIGNMENT_OUTPUT}

#This command is to run pal2nal; note the input are the aligned proteins and the unaligned CDS files
```

_Note: PAL2NAL is assigned as a variable! It is working by matching protein and CDS files by their IDs._


