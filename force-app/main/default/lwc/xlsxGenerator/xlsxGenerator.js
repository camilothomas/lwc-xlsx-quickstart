import { LightningElement } from 'lwc';
import buildWorkbook from '@salesforce/apex/XlsxGenerator.buildWorkbook';

export default class XlsxGenerator extends LightningElement {
    handleGenerateXlsxClick() {
        this.buildWorkbook();
    }

    buildWorkbook() {
        buildWorkbook()
            .then(response => {
                this.downloadExcel(response, 'example.xlsx');
            })
            .catch(error => {
                console.log(error);
            });
    }

    downloadExcel(base64Data, fileName) {
        const link = document.createElement('a');
        link.href = 'data:application/vnd.openxmlformats-officedocument.spreadsheetml.sheet;base64,' + base64Data;
        link.download = fileName;
        link.click();
    }    
}
