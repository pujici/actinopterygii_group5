# Genome Project: Part III

## Authors: Sophie Goubert, Ashleen Akkal, Ivona Pujic, Noah Christe, Cassandra Raul

## Date: Oct 26, 2026
### Version control through GitHub

### How to Run:
### To run this script, save it as genomics_project_03.sh and execute it in your terminal using Bash. You will need to have internet access to download the necessary files.
### This script should be run in the bash shell. It demonstrates the use of loops to automate tasks.

### Purpose: Prepare a CDS and protein files with short and identical headers. Additionally, clean and rename sequence headers using the `seqkit` command, and create a document that can keep track of the original header names.

## Overivew of OrthoFinder
OrthoFinder is a tool used in comparative genomics.
    
- It can find Orthogroups and orthologs
- Infer rooted gene trees for all orthogroups
- identifies all the gene duplication events in the said trees
- Infers a rooted species tree for the species being analyzed
- Maps the gene duplication events from the gene trees to branches in the species

