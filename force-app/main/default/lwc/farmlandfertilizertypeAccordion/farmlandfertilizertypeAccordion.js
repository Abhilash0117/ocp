import { LightningElement, track, wire, api } from 'lwc';
    import getFertilizersWithUsage from '@salesforce/apex/FertilizerController.getFertilizersWithUsage';
    import getFarmlandCropInfo from '@salesforce/apex/FertilizerController.getFarmlandCropInfo';
    import saveFertilizerUsages from '@salesforce/apex/FertilizerController.saveFertilizerUsages';
    import getOtherFertilizerIds from '@salesforce/apex/FertilizerController.getOtherFertilizerIds';
    import { ShowToastEvent } from 'lightning/platformShowToastEvent';
    import { NavigationMixin } from 'lightning/navigation';
    import { refreshApex } from '@salesforce/apex';
    import { loadStyle } from "lightning/platformResourceLoader";
    import { CloseActionScreenEvent } from 'lightning/actions';

    export default class FarmlandfertilizertypeAccordion extends NavigationMixin(LightningElement) {
        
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
    @track showCropSelection = false;
    @track cropsInRabi;
    @track cropsInKharif;
    @track showSeasonSelection = false;
    @track selectedCrop = null;
    @track selectedSeason = null;
    @track selectedSeasonComboboxValue;


    _cropInfoWire;

    // connectedCallback() {
    // debugger;
    // this.loadOtherFertilizerIds();
    // this.isLoading = true;
    // loadStyle(this, 'c/fertilizerManagementStyles').catch(error => {
    //     console.error('Error loading styles:', error);
    // });


    // this.isMobile = window.matchMedia('(max-width: 480px)').matches;


    // Promise.resolve().then(() => {
    //     if (this._cropInfoWire) {
    //         refreshApex(this._cropInfoWire);
    //     }
    // });

    // getOtherFertilizerIds()
    // .then(result => {
    //     this.otherFertIdMap = result;
    //     console.log('Fetched Fert IDs:', JSON.stringify(this.otherFertIdMap));
    // })
    // .catch(error => {
    //     console.error('Error fetching Other Fert IDs:', error);
    // });
    //     this.initCropInfo();

    // }

    connectedCallback() {
        debugger
        console.log(' farmer record id==========>', this.recordId);
    this.isLoading = true;

    loadStyle(this, 'c/fertilizerManagementStyles').catch(error => {
        console.error('Error loading styles:', error);
    });

    this.isMobile = window.matchMedia('(max-width: 480px)').matches;

    setTimeout(() => {
        if (!this.recordId) {
            console.warn('recordId is not available yet in connectedCallback');
            return;
        }      
        this.fetchCropInfo();  
        this.loadOtherFertilizerIds();        
        this.initCropInfo();
    }, 200); 
}

    async loadOtherFertilizerIds() {
    try {
        this.otherFertIdMap = await getOtherFertilizerIds();
        console.log('Other fert IDs:', JSON.stringify(this.otherFertIdMap));
    } catch (err) {
        console.error(err);
    }
    }


    initCropInfo() {
    getFarmlandCropInfo({ farmerId: this.recordId })
        .then((data) => {
            this.cropsInRabi = data?.rabiCrop;
            this.cropsInKharif = data?.kharifCrop;

            const hasRabi = !!(this.cropsInRabi && String(this.cropsInRabi).trim());
            const hasKharif = !!(this.cropsInKharif && String(this.cropsInKharif).trim());

            if (!hasRabi && !hasKharif) {
                this.hasError = true;
                this.errorMessage = 'No crops selected in Rabi or Kharif season on this farmer.';
                this.selectedCrop = null;
                this.selectedSeason = null;
                this.showSeasonSelection = false;
                this.showToast('Error', this.errorMessage, 'error');
                this.handleCancel();
                return;
            }

            if (hasRabi && hasKharif) {
                this.showSeasonSelection = true;
                this.selectedSeason = null;
                this.selectedCrop = null;
            } else if (hasRabi) {
                const rabiCrops = this.cropsInRabi.split(';').map(c => c.trim()).filter(Boolean);
                if (rabiCrops.length === 1) {
                    this.selectedSeason = 'Rabi';
                    this.selectedCrop = rabiCrops[0];
                    this.selectedSeasonComboboxValue = `Rabi::${rabiCrops[0]}`;
                    this.showSeasonSelection = false;
                    this.fetchFertilizerData();
                } else {
                    this.showSeasonSelection = true;
                    this.selectedSeason = null;
                    this.selectedCrop = null;
                }
            } else if (hasKharif) {
                const kharifCrops = this.cropsInKharif.split(';').map(c => c.trim()).filter(Boolean);
                if (kharifCrops.length === 1) {
                    this.selectedSeason = 'Kharif';
                    this.selectedCrop = kharifCrops[0];
                    this.selectedSeasonComboboxValue = `Kharif::${kharifCrops[0]}`;
                    this.showSeasonSelection = false;
                    this.fetchFertilizerData();
                } else {
                    this.showSeasonSelection = true;
                    this.selectedSeason = null;
                    this.selectedCrop = null;
                }
            }
        })
        .catch((error) => {
            this.hasError = true;
            this.errorMessage = error?.body?.message || 'Error fetching crop info';
            this.showToast('Error', this.errorMessage, 'error');
            this.handleCancel();
        })
        .finally(() => {
            this.isLoading = false;
        });
    }

    handleScroll() {
    const combo = this.template.querySelector('.picklist-combobox');
    if (combo) {
        combo.blur();
    }
    }

    // @wire(getFarmlandCropInfo, { farmerId: '$recordId' })
    // wiredCropInfo(result) {
    // debugger;
    // this._cropInfoWire = result;
    // const { data, error } = result;
    // console.log('recordId' + this.recordId);
    // this.isLoading = false;

    // if (data) {
    //     this.cropsInRabi = data.rabiCrop;
    //     this.cropsInKharif = data.kharifCrop;


    //     const hasRabi = !!(this.cropsInRabi && String(this.cropsInRabi).trim());
    //     const hasKharif = !!(this.cropsInKharif && String(this.cropsInKharif).trim());

    //     if (!hasRabi && !hasKharif) {
    //         this.hasError = true;
    //         this.errorMessage = 'No crops selected in Rabi or Kharif season on this farmer.';
    //         this.selectedCrop = null;
    //         this.selectedSeason = null;
    //         this.showSeasonSelection = false;
    //         this.showToast('Error', this.errorMessage, 'error');
    //         this.handleCancel();
    //         return;
    //     }

    //     if (hasRabi && hasKharif) {
    //         this.showSeasonSelection = true;
    //         this.selectedSeason = null;
    //         this.selectedCrop = null;
    //     } else if (hasRabi) {
    //         const rabiCrops = this.cropsInRabi.split(';').map(c => c.trim()).filter(Boolean); 
    //         if (rabiCrops.length === 1) {
    //             this.selectedSeason = 'Rabi';
    //             this.selectedCrop = rabiCrops[0];
    //             this.selectedSeasonComboboxValue = `Rabi::${rabiCrops[0]}`;
    //             this.showSeasonSelection = false;
    //             this.fetchFertilizerData();
    //         } else {
    //             this.showSeasonSelection = true;
    //             this.selectedSeason = null;
    //             this.selectedCrop = null;
    //         }
    //     } else if (hasKharif) {
    //         const kharifCrops = this.cropsInKharif.split(';').map(c => c.trim()).filter(Boolean); 
    //         if (kharifCrops.length === 1) {
    //             this.selectedSeason = 'Kharif';
    //             this.selectedCrop = kharifCrops[0];
    //             this.selectedSeasonComboboxValue = `Kharif::${kharifCrops[0]}`;
    //             this.showSeasonSelection = false;
    //             this.fetchFertilizerData();
    //         } else {
    //             this.showSeasonSelection = true;
    //             this.selectedSeason = null;
    //             this.selectedCrop = null;
    //         }
    //     }
    // } else if (error) {
    //     this.hasError = true;
    //     this.showToast('Error', 'Error fetching crop info', 'error');
    // }
    // }

     async fetchCropInfo() {
        try {
            const result = await getFarmlandCropInfo({ farmerId: this.recordId });
            this._cropInfoWire = result;
            const { data, error } = result;
            console.log('recordId' + this.recordId);
            this.isLoading = false;

            if (data) {
                this.cropsInRabi = data.rabiCrop;
                this.cropsInKharif = data.kharifCrop;

                const hasRabi = !!(this.cropsInRabi && String(this.cropsInRabi).trim());
                const hasKharif = !!(this.cropsInKharif && String(this.cropsInKharif).trim());

                if (!hasRabi && !hasKharif) {
                    this.hasError = true;
                    this.errorMessage = 'No crops selected in Rabi or Kharif season on this farmer.';
                    this.selectedCrop = null;
                    this.selectedSeason = null;
                    this.showSeasonSelection = false;
                    this.showToast('Error', this.errorMessage, 'error');
                    this.handleCancel();
                    return;
                }

                if (hasRabi && hasKharif) {
                    this.showSeasonSelection = true;
                    this.selectedSeason = null;
                    this.selectedCrop = null;
                } else if (hasRabi) {
                    const rabiCrops = this.cropsInRabi.split(';').map(c => c.trim()).filter(Boolean); 
                    if (rabiCrops.length === 1) {
                        this.selectedSeason = 'Rabi';
                        this.selectedCrop = rabiCrops[0];
                        this.selectedSeasonComboboxValue = `Rabi::${rabiCrops[0]}`;
                        this.showSeasonSelection = false;
                        this.fetchFertilizerData();
                    } else {
                        this.showSeasonSelection = true;
                        this.selectedSeason = null;
                        this.selectedCrop = null;
                    }
                } else if (hasKharif) {
                    const kharifCrops = this.cropsInKharif.split(';').map(c => c.trim()).filter(Boolean); 
                    if (kharifCrops.length === 1) {
                        this.selectedSeason = 'Kharif';
                        this.selectedCrop = kharifCrops[0];
                        this.selectedSeasonComboboxValue = `Kharif::${kharifCrops[0]}`;
                        this.showSeasonSelection = false;
                        this.fetchFertilizerData();
                    } else {
                        this.showSeasonSelection = true;
                        this.selectedSeason = null;
                        this.selectedCrop = null;
                    }
                }
            } else if (error) {
                this.hasError = true;
                this.showToast('Error', 'Error fetching crop info', 'error');
            }
        } catch (error) {
            this.isLoading = false;
            this.hasError = true;
            this.showToast('Error', 'Error fetching crop info', 'error');
            console.error('Error in fetching crop info: ', error);
        }
    }

    fetchFertilizerData() {
    debugger;
    if (!this.selectedCrop || !this.selectedSeason) {
        this.showToast('Warning', 'Please select a crop and season before proceeding.', 'warning');
        return;
    }

    this.isLoading = true;
    getFertilizersWithUsage({
        recordId: this.recordId,
        objectType: this.normalizedObjectApiName,
        selectedSeason: this.selectedSeason,
        selectedCrop: this.selectedCrop
    })
        .then((data) => {
            this.hasError = false;
            this.errorMessage = '';
            this.processFertilizerData(data);
        })
        .catch((error) => {
            this.hasError = true;
            this.errorMessage = error.body?.message || 'Error loading data';
            this.showToast('Error', this.errorMessage, 'error');
            this.resetGroupedFertilizers();
        })
        .finally(() => {
            this.isLoading = false;
        });
    }

    get normalizedObjectApiName() {
    return this.objectApiName ? this.objectApiName.toLowerCase() : 'Farmer__c';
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
            const fertilizer = { ...wrapper.fertilizer }; // Clone fertilizer object
            const usage = wrapper.usage ? { ...wrapper.usage } : this.createEmptyUsage(fertilizer.Id);

            const item = {
                ...fertilizer,
                Id: fertilizer.Id,
                Name: fertilizer.Name,
                Type__c: fertilizer.Type__c,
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
    console.log('this.groupedFertilizers==>' + this.groupedFertilizers);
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
        Current_Stock__c: null,
        Current_Stock_UOM__c: null,
        Feedback__c: null,
        Annual_Traded_UOM__c: null
    };
    }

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
    debugger;
    console.log('handleSubmit' + JSON.stringify(this.modifiedRecords));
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
                }else if (row.fertilizerType === 'Other') {
                    fertId = this.otherFertIdMap['Other'];
                }
                

                console.log('Fert Id ==>',fertId);

                usagesToSave.push({
                    Fertilizer__c: fertId,
                    Biofertilizer_use_Name_and_quantity__c: row.fertilizerName,
                    Consumption_Quantity__c: row.consumptionQty,
                    Consumption_UOM__c: row.consumptionUOM,
                    MRP_Quantity__c: row.mrpQty,
                    MRP_UOM__c: row.mrpUOM,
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

    const childTables = this.template.querySelectorAll('c-farmlandfertilizer-table, c-farmland-fertilizer-table-viewer');
    let allValid = true;
    childTables.forEach(table => {
        if (table.validateInputs && !table.validateInputs()) {
            allValid = false;
        }
    });

    if (!allValid) {
        this.isLoading = false;
        return;
    }

    try {
        console.log('Coming ==>', JSON.stringify(usagesToSave))
        await saveFertilizerUsages({
            usages: usagesToSave,
            recordId: this.recordId,
            objectType: this.normalizedObjectApiName,
            selectedCrop: this.selectedCrop,
            selectedSeason: this.selectedSeason
        });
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

    get seasonOptions() {
    const options = [];

    if (this.cropsInRabi) {
        this.cropsInRabi.split(';').forEach(crop => {
            const trimmedCrop = crop.trim();
            if (trimmedCrop) {
                options.push({
                    label: `${trimmedCrop} (Rabi)`,
                    value: `Rabi::${trimmedCrop}`
                });
            }
        });
    }

    if (this.cropsInKharif) {
        this.cropsInKharif.split(';').forEach(crop => {
            const trimmedCrop = crop.trim();
            if (trimmedCrop) {
                options.push({
                    label: `${trimmedCrop} (Kharif)`,
                    value: `Kharif::${trimmedCrop}`
                });
            }
        });
    }

    return options;
    }

    handleSeasonChange(event) {
    debugger;
    const combinedValue = event.detail.value;
    const [season, crop] = combinedValue.split('::');
    this.selectedSeason = season;
    this.selectedCrop = crop;
    this.selectedSeasonComboboxValue = combinedValue;
    }

    handleSeasonNext() {
    debugger;
    if (!this.selectedSeason || !this.selectedCrop) {
        this.showToast('Error', 'Please select a crop to proceed.', 'error');
        return;
    }

    this.showSeasonSelection = false;
    this.fetchFertilizerData();
    }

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