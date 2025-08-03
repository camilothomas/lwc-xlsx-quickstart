public with sharing class XlsxGenerator {
    @AuraEnabled(cacheable=false)
    public static String buildWorkbook() {
        // Create a new workbook
        xlsx.Builder b = new xlsx.Builder();
        b.setFileName('SampleWorkbook.xlsx');
        b.setTitle('Sample Workbook');
        b.setIncludeDefaultStyles(true);
        
        Integer wi = b.addWorksheet('Sheet1');
        b.addTextCell(wi, 0, 0, 'Hello World', xlsx.StylesBuilder.getHeaderStyleIndex(0,0,1));
        b.addTextCell(wi, 1, 0, 'Hello Mars', xlsx.StylesBuilder.getHeaderStyleIndex(1,0,1));
        b.addTextCell(wi, 2, 0, 'Hello Mercury', xlsx.StylesBuilder.getHeaderStyleIndex(2,0,1));

        Integer ri = 1;
        for (Integer i = 0; i < 10; i++) {
            b.addTextCell(wi, 0, ri, 'Any Text 1');
            b.addTextCell(wi, 1, ri, 'Any Text 2');
            b.addTextCell(wi, 2, ri, 'Any Text 3');
            ri++;
        }
        Blob xlsxBlob = xlsx.Build.asBlob(b);
        return EncodingUtil.base64Encode(xlsxBlob);
    }
}
