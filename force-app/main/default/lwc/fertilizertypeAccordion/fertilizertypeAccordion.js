import { LightningElement, track, wire, api } from 'lwc';
import getFertilizersWithUsage from '@salesforce/apex/FertilizerController.getFertilizersWithUsage';
import getOtherFertilizerIds from '@salesforce/apex/FertilizerController.getOtherFertilizerIds';
import getFertilizerTypePicklistValues from '@salesforce/apex/FertilizerController.getFertilizerTypePicklistValues';
import saveFertilizerUsages from '@salesforce/apex/FertilizerController.saveFertilizerUsages';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { NavigationMixin } from 'lightning/navigation';
import { refreshApex } from '@salesforce/apex';
import { loadStyle } from "lightning/platformResourceLoader";
import { CloseActionScreenEvent } from 'lightning/actions';


export default class FertilizertypeAccordion extends NavigationMixin(LightningElement) {
    @api recordId;
    @api objectApiName;
    
    @track groupedFertilizers = {
        Primary: [],
        Secondary: [],
        Nano: [],
        Bio: []
    };
    @track isLoading = true;
    activeSections = ['Primary Fertilizer'];
    @track modifiedRecords = new Map();
    wiredFertilizerData;
    @track hasError = false;
    @track errorMessage = '';
    @track isMobile = false;

    connectedCallback() {
        debugger;
        this.loadOtherFertilizerIds();
        this.isLoading = true;
        loadStyle(this, 'c/fertilizerManagementStyles').catch(error => {
            console.error('Error loading styles:', error);
        });
        
        // Detect if running in mobile context
        this.isMobile = window.matchMedia('(max-width: 480px)').matches;
        
        // if (!this.recordId || !this.objectApiName) {
        //     this.hasError = true;
        //    // this.errorMessage = 'This component must be placed on a record page';
        //     this.isLoading = false;
        // }

         getOtherFertilizerIds()
        .then(result => {
            this.otherFertIdMap = result;
            console.log('Fetched Fert IDs:', JSON.stringify(this.otherFertIdMap));
        })
        .catch(error => {
            console.error('Error fetching Other Fert IDs:', error);
        });
    }

     async loadOtherFertilizerIds() {
        try {
            this.otherFertIdMap = await getOtherFertilizerIds();
            console.log('Other fert IDs:', JSON.stringify(this.otherFertIdMap));
        } catch (err) {
            console.error(err);
        }
    }

    handleScroll() {
        const combo = this.template.querySelector('.picklist-combobox');
        if (combo) {
            combo.blur(); 
        }
    }

    @wire(getFertilizersWithUsage, {
        recordId: '$recordId',
        objectType: '$normalizedObjectApiName'
    })
    wiredFertilizers(result) {
        debugger;
        this.wiredFertilizerData = result;
        const { error, data } = result;

        if (data) {
            this.hasError = false;
            this.errorMessage = '';
            this.processFertilizerData(data);
            
        } else if (error) {
            this.hasError = true;
            this.errorMessage = error.body?.message || 'Error loading data';
            this.showToast('Error', this.errorMessage, 'error');
            this.resetGroupedFertilizers();
        }
        this.isLoading = false;
    }

    get normalizedObjectApiName() {
        return this.objectApiName ? this.objectApiName.toLowerCase() : 'Farmlands__c';
    }

    processFertilizerData(data) {
        debugger;
        const grouped = {
            Primary: [],
            Secondary: [],
            Nano: [],
            Bio: []
        };

        if (data && data.length > 0) {
            debugger;
            data.forEach((wrapper, index) => {
                const fertilizer = {...wrapper.fertilizer}; // Clone fertilizer object
                const usage = wrapper.usage ? {...wrapper.usage} : this.createEmptyUsage(fertilizer.Id);

                const item = {
                    ...fertilizer,
                    Id : fertilizer.Id,
                    Name :fertilizer.Name   ,
                    Type__c :fertilizer.Type__c,
                    usage: usage,
                    serialNumber: index + 1
                };

                switch (fertilizer.Type__c) {
                    case 'Primary Fertilizer':
                        grouped.Primary.push(item);
                        break;
                    case 'Secondary/Micronutrients':
                        grouped.Secondary.push(item);
                        break;
                    case 'Nano Fertilizer':
                        grouped.Nano.push(item);
                        break;
                    case 'Biofertilizer':
                        grouped.Bio.push(item);
                        break;
                    default:
                        console.warn('Unknown fertilizer type:', fertilizer.Type__c);
                }
            });
        }

        this.groupedFertilizers = grouped;
        console.log('this.groupedFertilizers==>'+this.groupedFertilizers);
    }

    resetGroupedFertilizers() {
        this.groupedFertilizers = {
            Primary: [],
            Secondary: [],
            Nano: [],
            Bio: []
        };
    }

    createEmptyUsage(fertilizerId) {
        return {
            Id: null,
            Fertilizer__c: fertilizerId,
            Consumption_Quantity__c: null,
            Consumption_UOM__c: null,
            MRP_Quantity__c: null,
            MRP_UOM__c: null,
            Dealer_Margin_Quantity__c: null,
            Margin_UOM__c: null,
            Annual_Traded_Vol_Kg_Quantity__c: null,
             Annual_Traded_UOM__c:null,
            Current_Stock__c: null,
            Current_Stock_UOM__c: null,
            Feedback__c: null
           
        };
    }

    //Second and Third Handle Change
    handleFieldChange1(event) {
        debugger;
        const { id, field, value } = event.detail;

        if (!this.modifiedRecords.has(id)) {
            this.modifiedRecords.set(id, {
                fertilizerId: id,
                usage: this.createEmptyUsage(id)
            });
        }

        const record = this.modifiedRecords.get(id);
        record.usage[field] = value;
        this.modifiedRecords.set(id, record);
    }


    // First and Fourth Handle Change.
    handleFieldChange(event) {
        debugger;
    const { id, field, value, usage } = event.detail;

    if (!this.modifiedRecords.has(id)) {
        this.modifiedRecords.set(id, {
            fertilizerId: id,
            usage: this.createEmptyUsage(id)
        });
    }

    const record = this.modifiedRecords.get(id);
    record.usage = { ...record.usage, ...usage }; 
    this.modifiedRecords.set(id, record);
}


    async handleSubmit() {
        console.log('handleSubmit'+JSON.stringify(this.modifiedRecords));
        debugger;
        this.isLoading = true;

        if (!this.otherFertIdMap || Object.keys(this.otherFertIdMap).length === 0) {
            this.otherFertIdMap = await getOtherFertilizerIds();
            console.log('Fetched Other Fert IDs in Submit:', JSON.stringify(this.otherFertIdMap));
        }

        const usagesToSave = Array.from(this.modifiedRecords.values()).map(record => record.usage);

        const otherChild = this.template.querySelector('c-farmland-other-fertilizer-table-viewer');
    if (otherChild) {
        const otherRows = otherChild.getOtherFertilizerData();
        console.log('otherRows ==>',JSON.stringify(otherRows));
        if (otherRows && otherRows.length > 0) {
            otherRows.forEach(row => {
                console.log('Row Fertilizer Type:', row.fertilizerType);
                if (!row.fertilizerType) return;

                let fertId;
                if (row.fertilizerType === 'Primary') {
                    fertId = this.otherFertIdMap['Other(Primary)'];
                } else if (row.fertilizerType === 'Secondary') {
                    fertId = this.otherFertIdMap['Other(Secondary)'];
                } else if (row.fertilizerType === 'Bio') {
                    fertId = this.otherFertIdMap['Other(Biofertilizer)'];
                }else if(row.fertilizerType === 'Other'){
                    fertId = this.otherFertIdMap['Other'];
                }

                console.log('Fert Id ==>',fertId);
                console.log('usages to save===>',JSON.stringify(usagesToSave));

                usagesToSave.push({
                    Fertilizer__c: fertId,
                    Biofertilizer_use_Name_and_quantity__c: row.fertilizerName,
                    Consumption_Quantity__c: row.consumptionQty,
                    Consumption_UOM__c: row.consumptionUOM,
                    MRP_Quantity__c: row.mrpQty,
                    MRP_UOM__c: row.mrpUOM,
                    Margin_UOM__c: row.marginUOM,
                    Dealer_Margin_Quantity__c: row.marginQty,
                    Annual_Traded_Vol_Kg_Quantity__c: row.annualVol,
                    //c/accountCreationTableAnnual_Traded_UOM__c: row.annualTradedUOM,
                    Current_Stock__c: row.currentStock,
                    Current_Stock_UOM__c :row.currentStockUOM,
                    Feedback__c: row.feedback,
                    Annual_Traded_UOM__c: row.annualTradedUOM,
                });
            });
        }
    }

        if (usagesToSave.length === 0) {
            this.showToast('Warning', 'No changes detected', 'warning');
            this.isLoading = false;
            return;
        }

        const childTables = this.template.querySelectorAll('c-fertilizer-table, c-fertilizer-table-viewer');


        console.log('childTables==>'+childTables);
        let allValid = true;

        childTables.forEach(table => {
            if (table.validateInputs && !table.validateInputs()) {
                allValid = false;
            }
        });

        // if (!allValid) {
        //  this.showToast('Error', 'Please fill all required fields', 'error');
        //     this.isLoading = false;
        //     return;
        // }

        try {
            await saveFertilizerUsages({
                usages: usagesToSave,
                recordId: this.recordId,
                objectType: this.normalizedObjectApiName
            });
            // Refresh the wired Apex data
           await refreshApex(this.wiredFertilizerData);
            
            this.showToast('Success', 'Fertilizer usages saved successfully', 'success');
            this.modifiedRecords.clear();
             this.handleCancel();
            
           
        } catch (error) {
            this.showToast('Error', error.body?.message || 'Error saving data', 'error');
        } finally {
            this.isLoading = false;
        }
    }

  // Handle Cancel
    handleCancel() {
        this.dispatchEvent(new CloseActionScreenEvent());
        this.closeModal();
    }
    closeModal() {
        const closeEvent = new CustomEvent('cancel');
        this.dispatchEvent(closeEvent);
    }

    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({
            title,
            message,
            variant
        }));
    }
}