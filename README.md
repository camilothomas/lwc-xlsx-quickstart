# lwc-xlsx-quickstart

A small Salesforce DX project that drops a **Generate XLSX** button on a Lightning record page. The button asks Apex to build a sample workbook and downloads it in the browser.

The workbook is not built by code in this repo. `XlsxGenerator` calls [lightweight-xlsx-util](https://github.com/jfwberg/lightweight-xlsx-util) by Justus van den Berg, an on-platform Apex library that writes `.xlsx` files with `Compression.ZipWriter` (API 63.0 / Spring '25 or later). This project is a hobby quickstart around that library: one hardcoded sheet, one download.

## lightweight-xlsx-util

[lightweight-xlsx-util](https://github.com/jfwberg/lightweight-xlsx-util) is MIT licensed. Copyright 2025 Justus van den Berg. See that repo's [LICENSE](https://github.com/jfwberg/lightweight-xlsx-util/blob/main/LICENSE).

This repository does not include the library, and `sfdx-project.json` does not declare a package dependency. `XlsxGenerator` calls three classes with no namespace prefix:

- `Builder`
- `StylesBuilder`
- `Build`

Those classes live in the library under `force-app/package` (`global with sharing class Builder`, and the same unqualified names for `StylesBuilder` and `Build`).

The library also publishes version 0.9.0 of **Lightweight - XLSX Util** from a project whose namespace is `xlsx`:

| Package | Install |
| --- | --- |
| Managed | `sf package install --wait 30 --security-type AllUsers --package 04tP3000001ytNdIAI` |
| Unlocked | `sf package install --wait 30 --security-type AllUsers --package 04tP3000001ytPFIAY` |

Either install exposes `xlsx.Builder`, `xlsx.StylesBuilder`, and `xlsx.Build`. This repo used that prefix until it was removed, so those packages do not match the Apex as it is now.

Deploy the library source into the same org first, so the classes land without a namespace. Use a Developer Edition org, or a scratch org created from this repo (`"namespace": ""`). Do not create the scratch org from the library project: that `sfdx-project.json` sets `"namespace": "xlsx"`, and a namespaced scratch org would put the classes back under `xlsx`.

```bash
git clone https://github.com/jfwberg/lightweight-xlsx-util.git
cd lightweight-xlsx-util
sf project deploy start --source-dir force-app/package --target-org my-org
```

This quickstart only builds a workbook. It does not call the library's parser, and it does not use the separate XLSX-to-LLM package.

## Prerequisites and setup

- [Salesforce CLI](https://developer.salesforce.com/docs/atlas.en-us.sfdx_setup.meta/sfdx_setup/sfdx_setup_intro.htm) (`sf`)
- A [Developer Edition](https://developer.salesforce.com/signup) org, or a Dev Hub that can create a scratch org
- The library classes already deployed, as above
- An org on API 63.0 or later. This project's `sourceApiVersion` is `64.0`

`sfdx-project.json` names the project `lwc-xlsx-quickstart`, points the default package directory at `force-app`, leaves `namespace` empty, and sets `sfdcLoginUrl` to `https://login.salesforce.com`. There is no second-generation package. `sf project deploy start` deploys that default directory.

Developer Edition:

```bash
sf org login web --instance-url https://login.salesforce.com --alias my-org --set-default
sf project deploy start --target-org my-org
```

Scratch org. The definition in `config/project-scratch-def.json` is a Developer edition org with Lightning Experience enabled:

```bash
sf org create scratch \
  --definition-file config/project-scratch-def.json \
  --alias lwc-xlsx \
  --set-default \
  --duration-days 7
sf project deploy start
```

Deploy the library source before this project. `XlsxGenerator` will not compile until `Builder`, `StylesBuilder`, and `Build` exist in the org.

Node.js is only needed for the local scripts in `package.json` (`npm run lint`, `npm test`). Nothing in the org deploy depends on them.

## Usage

`xlsxGenerator` is exposed only on Lightning record pages (`lightning__RecordPage`). After deploy, edit a record page in Lightning App Builder, add **xlsxGenerator**, and save. The component does not read the record.

**Generate XLSX** calls `XlsxGenerator.buildWorkbook` and downloads the base64 response as `example.xlsx`:

```javascript
import buildWorkbook from '@salesforce/apex/XlsxGenerator.buildWorkbook';

buildWorkbook().then((response) => {
    const link = document.createElement('a');
    link.href =
        'data:application/vnd.openxmlformats-officedocument.spreadsheetml.sheet;base64,' +
        response;
    link.download = 'example.xlsx';
    link.click();
});
```

The Apex method builds one fixed sheet and returns it base64-encoded. Worksheet, column, and row indexes are zero-based, which is how the library addresses cells:

```apex
Builder b = new Builder();
b.setFileName('SampleWorkbook.xlsx');
b.setTitle('Sample Workbook');
b.setIncludeDefaultStyles(true);

Integer wi = b.addWorksheet('Sheet1');
b.addTextCell(wi, 0, 0, 'Hello World', StylesBuilder.getHeaderStyleIndex(0, 0, 1));
b.addTextCell(wi, 1, 0, 'Hello Mars', StylesBuilder.getHeaderStyleIndex(1, 0, 1));
b.addTextCell(wi, 2, 0, 'Hello Mercury', StylesBuilder.getHeaderStyleIndex(2, 0, 1));

Integer ri = 1;
for (Integer i = 0; i < 10; i++) {
    b.addTextCell(wi, 0, ri, 'Any Text 1');
    b.addTextCell(wi, 1, ri, 'Any Text 2');
    b.addTextCell(wi, 2, ri, 'Any Text 3');
    ri++;
}
Blob xlsxBlob = Build.asBlob(b);
return EncodingUtil.base64Encode(xlsxBlob);
```

The file the browser saves is `example.xlsx`. `setFileName('SampleWorkbook.xlsx')` is the name stored on the workbook, not the download name. The sheet is `Sheet1`: a header row (`Hello World`, `Hello Mars`, `Hello Mercury`) and ten rows of `Any Text 1`, `Any Text 2`, `Any Text 3`.

`StylesBuilder.getHeaderStyleIndex` takes the cell's column, the table's first column, and the table's last column. The sample passes `1` as that last column while the sheet writes columns `0`, `1`, and `2`.

For anything beyond this sample (numbers, formulas, merges, parsing), use the library's own [examples](https://github.com/jfwberg/lightweight-xlsx-util/tree/main/examples) and README. Change `XlsxGenerator` if you want different cells; the button always calls this one method.

## Project structure

```
sfdx-project.json                         lwc-xlsx-quickstart, default dir force-app, no namespace, API 64.0
config/project-scratch-def.json           Developer edition scratch org, Lightning Experience on
force-app/main/default/classes/
  XlsxGenerator.cls                       AuraEnabled buildWorkbook()
force-app/main/default/lwc/xlsxGenerator/
  xlsxGenerator.html                      Generate XLSX button
  xlsxGenerator.js                        Apex call and download
  xlsxGenerator.js-meta.xml               exposed on lightning__RecordPage
  __tests__/xlsxGenerator.test.js         generated Jest stub
scripts/apex/hello.apex                   Salesforce DX template, unused by this feature
scripts/soql/account.soql                 Salesforce DX template, unused by this feature
package.json                              lint and LWC Jest scripts
```

## Limitations

- The workbook is hardcoded. There is no input, no record Id, and no SOQL. The component sits on record pages and ignores the record.
- Failures are written with `console.log`. The page does not show an error.
- `xlsxGenerator/__tests__/xlsxGenerator.test.js` is the CLI stub. The test is marked TODO and asserts `expect(1).toBe(1)`.
- Apex references are unqualified. Installing the published `xlsx` managed or unlocked package will not compile until those references are prefixed again, or the library source is deployed without that namespace.
- The library itself is bound by Apex governor limits, and its README says it does not support table styles, charts, or images. This sample does not exercise those gaps; it only writes a few text cells.
