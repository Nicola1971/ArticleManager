# ArticleManager 3.0
Manage Blog Posts and more: a sortable and searchable table of resources for **Evolution CMS 1.4, 3.x and 3.5.x**, based on **DocLister**.

Requires snippets: **DocLister** (phpthumb optional, for thumbnails).

Compatible with **PHP 7.4 – 8.x**.

**more info and instructions**: https://www.tattoocms.it/extras/modx-modules/article-manager-module.html

![article manager](https://github.com/Nicola1971/ArticleManager/blob/master/screen.png)

## Features
- Table of resources from one or more parent folders (DocLister)
- Configurable columns: any resource field or TV, with custom headings
- Sorting, search and pagination (DataTables), state kept while you browse the manager
- Export to **CSV**, **Excel**, **PDF** and **Print**
- Optional image column (with phpthumb thumbnails)
- Status column: published, unpublished, deleted
- Buttons: preview, edit, delete / undelete
- Header buttons: refresh, create resource and create weblink in each parent folder, images and files browser, module settings
- Edit and create resources in the Evo modal window (optional)
- Respects the manager permissions (`edit_document`, `new_document`, `delete_document`, `file_manager`)
- EvoFLAT dark mode
- Multilanguage (english, italian)

## Installation
Install from Extras/MyExtras, or copy `assets/modules/ArticleManager/` and create a module with the code of `install/assets/modules/ArticleManager.tpl` and its properties.

**Updating from 2.x**: delete the old `assets/modules/ArticleManager/` folder before uploading the new one (bootstrap, fonts and TableTools are no longer used). Then open the module configuration and check the new settings: the **List Snippet**, **Enable filter** and **Filter** (Ditto) options have been removed, use **DL Filter** instead.

## Module Settings

### DocLister
* **Parent folder(s)**: `parents`, comma separated ids
* **Depth**: `depth`
* **Max items in List**: `display` (`all` or a number)
* **Hide Folders**: `addWhereList` isfolder=0
* **Show Published Only**: `no` shows also unpublished and deleted resources (`showNoPublish`)
* **DL Filter**: DocLister `filters` parameter (optional), ie: `AND(tv:price:>:10)`
* **Order by** / **Order direction**: `orderBy`

### Columns
* **Columns (fields and TVs)**: ie `[+pagetitle+],[+longtitle+],[+description+],[+createdon+],[+documentTags+]`. A column can also combine fields: `[+pagetitle+] - [+longtitle+]`
* **Columns headings**: ie `Page Title,Long Title,Description,Date,Tags`
* **Max characters in columns**: long texts are cut (`0` = no limit). HTML is removed
* **Date format**: PHP `date()` format for `createdon`, `editedon`, `publishedon`, `pub_date`, `unpub_date`
* **Show Status Column**
* **Show Image** / **Image TV** (tv name, ie `image`) / **Thumbnails with phpthumb**

### Buttons
* **Preview Button**, **Delete Button**, **Show Buttons Label**
* **Edit in modal**: edit and create resources in the Evo modal window
* **Create Resource Button**, **Create Links Button**, **Images and Files Buttons**
* **Export buttons**: `csv,excel,pdf,print` (empty = no export)
* **Rows per page**

### Titles
Edit, Preview, Delete, New Resource, Create Resource, Create Link, Image, Image Gallery, File Gallery titles: leave empty to use the translated defaults.

# Changelog

### 3.0 (19-12-2026)
- **Recommended update**: includes security hardening; updating is recommended for all installations
- based only on **DocLister**: removed the **List Snippet** option (Ditto and List are no longer supported) and the Ditto filter options, new **DL Filter** option
- PHP 8.x compatibility (no more warnings or fatal errors)
- Evolution 3.x and 3.5.8+ compatibility (new manager security token for delete/undelete)
- new look based on the manager theme (EvoFLAT and dark mode), no more Bootstrap 3
- DataTables updated, new export buttons (CSV, Excel, PDF, Print) without Flash
- new options: Order by, Order direction, Max characters, Date format, Status column, Thumbnails with phpthumb, Images and Files buttons, Export buttons, Rows per page
- columns can combine more fields, dates are formatted and sorted correctly
- delete now asks for confirmation, undelete button for deleted resources
- buttons respect the manager permissions
- edit in the Evo modal window instead of a popup window
- multilanguage (english, italian)

### Beta 2.4.8
* restyle
* added config button

### Beta 2.4.7
* support for unpublished resource
* various fixes

### Beta 2.4.3
* added tvprefix parameter for Doclister (Thanks to AgelxNash)

### Beta 2.4
* New Navbar with refresh module, create resources, create links, manage images, manage files

### Beta 2.3
* Added Create Resource button

### Beta 2.2
* Added export to CVS and export to PDF buttons

### Beta 2.1.1
* New config parameter: **List Snippet**: Ditto, List (Clipper cms), DocLister

### Beta 2.1
* Tv Image support
* Disabled sorting for unsortable columns (buttons and images)
* tooltips

### Beta 2
* cleaned and rewritten code
* template variables and table Headings in the module configuration tab

### Beta 1
* first release
