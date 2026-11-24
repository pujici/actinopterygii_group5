Genome Project: Part 5b

## Authors: Sophie Goubert, Ashleen Akkal, Ivona Pujic, Noah Christe, Cassandra Raul

## Date: Nov 23, 2026
### Version control through GitHub

### How to Run:
### To run this script, save it as genomics_project_5b.sh and execute it in your terminal using Bash. You will need to have internet access to download the necessary files.
### This script should be run in the bash shell. 

### Purpose: To find which genes evolved under ositive slection in the actinopterygii animal group.

### Part 5b: Selection Analysis II

```
Goals:
1. Utilize the protein alignment and phylogentic tree to detect positive selection among genes
2. Create a table to analyze positive selection with Gene IDs and P-Values

```

For the selection analysis:

All gene names should be identical for all species. 
Your selection analysis filtered out genes that did not appear in all 15 species, so per NCBI nomenclature, your resulting genes should all be conserved.


## **Step: Identifying Branch Types **

After codon alignment, positive selction can be detected using BUSTED. This will help to identify where changes in proteins were favored. 

Positive selection is typically episodic; it happens on just a few sites and in just a few branches at a time. We are going to ask the question: Is there evidence that a gene experienced positive selection on at least one site and on a lease one branch of the phylogentic tree?

Types of branches:
            Tips: each of our living species
            Internal: common ancestor of two of our living species
            Stem: common ancestor of all of our living species

Foreground branches are all branches within our group!

They will look like this:

```

```

_Note: In actinopterygii, our fish are connected to the root of the phylogentic tree; there are 4 branches and no stem._

This information can be found in the phylogentic tree **actinopterygii_foreground.nwk** :

```

```

## **Step: Selection Analysis with HyPhy **

For selection analysis, you need:
    Inputs: Codon Alignments
            Phylogentic Tree with {Foreground} labels on branches 
    
    Outputs: BUSTED .json files

As a selection analysis, this task should only be perfermed on Single Copy Orthologs- be sure to use your table with only these genes!

The code for this loop will be:

```


```

_Note: Only branches of your phylogentic tree labeled with the {foreground} label will be tested._ 


## **Step: Creation of the Selection Table **

.json files are not typically legible for humans, so we need to convert the infromation into a file format that umans can read and compare.

To make this information legible, a table was created that notes only the critcal information: Orthogroup ID, Gene ID, and P-Value for Positive Selection.

To create this table:

```

```


The .json output files show:

| Orthogroup | Gene | p-value |
>| --- | --- | --- |
>| OG0011263 | Gene A | 0.06 |
>| OG0002156 | Gene B | 0.04 |


_This .json file output may generate more than 20 genes under positive selection; only the first 20 genes are shown._

_Genes under positive selection will have a p-value of >0.05._

This shows that the genes under positive selection within our actinopterygii group are:






