Genome Project: Part II

## Authors: Sophie Goubert, Ashleen Akkal, Ivona Pujic, Noah Christe, Cassandra Raul

## Date: Oct 14, 2026
### Version control through GitHub

### How to Run:
### To run this script, save it as genomics_project_05a.sh and execute it in your terminal using Bash. You will need to have internet access to download the necessary files.
### This script should be run in the bash shell. It demonstrates the use of loops to automate tasks.

### Purpose: To create alignmnet of Amino Acids and nucleotides for orthgroup to identify where there has been selection. 

### Project 5a Deliverables


### Workflow 
## 1. Copy and Rename nucleotide and protein files with gene id 
##### a. Read homSap_header_index.txt
##### b. Pull species and gene ID from columns 1 and 3 
##### c. Match gene ID to orthgroup 
##### d. Select gene ID and assign to varibale 
##### e. Add gene ID varibale to orthgroup name 
## 2. Remove stop codon from the nucleotide and protein sequence 
## 3. Download PAL2NAL
## 4. Run mafft and PAL2NAL 