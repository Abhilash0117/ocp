import { LightningElement,api } from 'lwc';

export default class TrialMatrixRedirection extends LightningElement {
     @api recordId;

    connectedCallback() {
      debugger;
      setTimeout(() => {
        this.openSecondComponent();
      }, 500);
        
    }

    openSecondComponent() {
      debugger;
      const pageUrl = `${window.location.origin}/lightning/n/Trial_Matrix_Viewer?c__recordId=` +this.recordId; //Trial_Matrix_Viewer - this is nothing but lightning page tab api name
        window.open(pageUrl, '_blank');
    }

   
}