import { LightningElement, track, api } from 'lwc';
import getTrialMembers from '@salesforce/apex/soilHealthCardController.getTrialMembers';
import updateSoilHealthCards from '@salesforce/apex/soilHealthCardController.updateSoilHealthCards';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { CloseActionScreenEvent } from 'lightning/actions';


export default class soilHealthCard extends LightningElement {
    @track farmerName = '';
    // @track address = '';
    @track teamMemberdata  = [];
    originalData = [];                 
    @track selectedRowIds = new Set(); 
    @track selectAllChecked = false;
    @track fieldsDisabled = true;
    @track _recordId;
    @api recordId;
    @track currentPage = 1;
    @track pageSize = 10;
    @track totalPages = 0;
    @track paginatedData = [];
    handleFilter(event) {
      const field= event.target.dataset.id
      if(field == 'farmerName' ){
            this.farmerName = event.target.value;  
            debugger          
        }
        // if(field == 'address'){
        //     this.address = event.target.value;
        // }   
        this.applyFilters();
    }
    connectedCallback() {
    debugger;
    const url = new URL(window.location.href);
    this._recordId = this.getParameterByName('recordId', url.href);
    if(this._recordId == null || this._recordId == ''){
        const href = url.href;
        const match = href.match(/\/([a-zA-Z0-9]{15,18})\/view/);
        this._recordId = match ? match[1] : null;
    }
    this.getData();
    }

    getParameterByName(name, urlSearch) {
        debugger;
        const params = new URLSearchParams(urlSearch);
        return params.get(name);
    }

    getData() {
        debugger;
        getTrialMembers({ trialId: this._recordId })
        .then(data => {
            this.originalData = data.map(tm => {
                const firstCard = tm.Soil_Health_Cards__r && tm.Soil_Health_Cards__r.length > 0 ? tm.Soil_Health_Cards__r[0] : {};
                return {
                    ...tm,
                    AvailableNitrogen: firstCard.Available_Nitrogen_N__c || '',
                    AvailablePhosphorous: firstCard.Availble_Phosphorous_P__c || '',
                    AvailablePotassium: firstCard.Available_Potassium_K__c || '',
                    Boron: firstCard.Boron_B__c || '',
                    CarbonStock: firstCard.Carbon_Stock_T_Ha__c || '',
                    Copper: firstCard.Copper_Cu__c || '',
                    Ec: firstCard.EC__c || '',
                    Iron: firstCard.Iron_Fe__c || '',
                    Manganese: firstCard.Manganese_Mn__c || '',
                    OrganicCarbon: firstCard.Organic_Carbon_SOC__c || '',
                    OrganicMatter: firstCard.Organic_Matter__c || '',
                    Sulphur: firstCard.Sulphur_S__c || '',
                    ph: firstCard.PH__c || '',
                    Zinc: firstCard.Zinc_Zn__c || '',
                    SoilDepth: firstCard.Soil_Depth__c || '',
                    SoilHealthIndex: firstCard.Soil_Health_Index__c || '',
                    dap: firstCard.DAP__c || '',
                    MOP1: firstCard.MOP_1__c || '',
                    Urea1: firstCard.Urea_1__c || '',
                    ssp: firstCard.SSP__c || '',
                    MOP2: firstCard.MOP_2__c || '',
                    Urea2: firstCard.Urea_2__c || '',
                    Tsp: firstCard.TSP__c || '',
                    MOP3: firstCard.MOP_3__c || '',
                    Urea3: firstCard.Urea_3__c || '',
                    fieldsDisabled: true
                };
            });
            this.teamMemberdata = [...this.originalData];
            this.totalPages = Math.ceil(this.teamMemberdata.length / this.pageSize);
            this.updatePaginatedData();
            this.error = undefined;
            console.log('data ===> ' + JSON.stringify(this.originalData));
            // this.currentPage = 1;
            // this.paginatedData();
        })
        .catch(error => {
            this.error = error.body.message;
            this.teamMemberdata = [];
        })
    }
    updatePaginatedData() {
        const start = (this.currentPage - 1) * this.pageSize;
        const end = start + this.pageSize;
        this.paginatedData = this.teamMemberdata.slice(start, end);
        this.paginatedData = this.paginatedData.map(member => {
            return {
                ...member,
                isSelected: this.selectedRowIds.has(member.Id),
                fieldsDisabled: !this.selectedRowIds.has(member.Id)
            };
        });
        this.selectAllChecked = this.paginatedData.length > 0 && this.paginatedData.every(member => this.selectedRowIds.has(member.Id));

    }
    handleNextPage() {
        debugger
    if (this.currentPage < this.totalPages) {
        this.currentPage++;
        this.updatePaginatedData();
        console.log("paginatedData.length=====>"+paginatedData.length);
        console.log("teamMemberdata.length=====>"+teamMemberdata.length);
    }
    }

    handlePrevPage() {
        if (this.currentPage > 1) {
            this.currentPage--;
            this.updatePaginatedData();
        }
    }
    applyFilters() {
        this.teamMemberdata = this.originalData.filter(member => {
            const farmerNameLower = this.farmerName?.toLowerCase();
            //const addressFilter = this.address?.toLowerCase();
            const matchesFarmer = farmerNameLower
                ? member.Farmland__r.Farmer__r.Name?.toLowerCase().includes(farmerNameLower)
                : true;
            console.log('matchesFarmer===>>>>',matchesFarmer);
            // const address = member.Farmland__r.Address__c || {};
            // const matchesAddress = addressFilter
            //     ? (address.street?.toLowerCase().includes(addressFilter) ||
            //     address.city?.toLowerCase().includes(addressFilter) ||
            //     address.postalCode?.toLowerCase().includes(addressFilter) ||
            //     address.country?.toLowerCase().includes(addressFilter) ||
            //     address.countryCode?.toLowerCase().includes(addressFilter))
            //     : true;
            // return matchesFarmer && matchesAddress;
            return matchesFarmer
        });
        this.totalPages = Math.ceil(this.teamMemberdata.length / this.pageSize);
        this.currentPage = 1;
        this.updatePaginatedData();
    }
    handleInput(event) {
        const field = event.target.dataset.id;
        const rowId = event.target.dataset.rowId;
        const value = event.target.value;

        this.teamMemberdata = this.teamMemberdata.map(member => {
            if (member.Id === rowId) {
                return { ...member, [field]: value };
            }
            return member;
        });
    }
        
    handleRowCheckboxChange(event) {
        const rowId = event.target.dataset.id;
        const isChecked = event.target.checked;

        // Update selectedRowIds
        if (isChecked) {
            this.selectedRowIds.add(rowId);
        } else {
            this.selectedRowIds.delete(rowId);
        }

        // Update the current page data
        this.paginatedData = this.paginatedData.map(member => {
            if (member.Id === rowId) {
                return { ...member, isSelected: isChecked, fieldsDisabled: !isChecked };
            }
            return member;
        });

        // Reflect changes in the original teamMemberdata too
        this.teamMemberdata = this.teamMemberdata.map(member => {
            if (member.Id === rowId) {
                return { ...member, isSelected: isChecked, fieldsDisabled: !isChecked };
            }
            return member;
        });
        
        

        // Recalculate if all checkboxes on this page are selected
        this.selectAllChecked = this.paginatedData.every(member => this.selectedRowIds.has(member.Id));

    }

    
        handleSelectedAll(event) {
        this.selectAllChecked = event.target.checked;

        // Only affect current paginated records
        this.paginatedData = this.paginatedData.map(member => {
            if (this.selectAllChecked) {
                this.selectedRowIds.add(member.Id);
            } else {
                this.selectedRowIds.delete(member.Id);
            }

            return {
                ...member,
                isSelected: this.selectAllChecked,
                fieldsDisabled: !this.selectAllChecked
            };
        });

        // Also update the main data reference to reflect changes
        this.teamMemberdata = this.teamMemberdata.map(member => {
            const isOnPage = this.paginatedData.some(p => p.Id === member.Id);
            if (isOnPage) {
                return {
                    ...member,
                    isSelected: this.selectAllChecked,
                    fieldsDisabled: !this.selectAllChecked
                };
            }
            return member;
        });

        // Update checkboxes visually
        this.template.querySelectorAll('lightning-input[type="checkbox"]')
            .forEach(input => {
                const isRowCheckbox = input.dataset.id && input.dataset.id !== 'checkbox';
                if (isRowCheckbox) {
                    input.checked = this.selectAllChecked;
                }
            });
    }

    handleSave() {
        debugger
        const selectedRecords = this.teamMemberdata.filter(row => this.selectedRowIds.has(row.Id));
        const recordsToSave = this.teamMemberdata
            .filter(member => this.selectedRowIds.has(member.Id))
            .map(member => {
                const cardId = member.Soil_Health_Cards__r?.[0]?.Id;
                const record = {
                    Trial_Member__c: member.Id,
                    Available_Nitrogen_N__c: member.AvailableNitrogen,
                    Availble_Phosphorous_P__c: member.AvailablePhosphorous,
                    Available_Potassium_K__c: member.AvailablePotassium,
                    Boron_B__c: member.Boron,
                    Carbon_Stock_T_Ha__c: member.CarbonStock,
                    Copper_Cu__c: member.Copper,
                    EC__c: member.Ec,
                    Iron_Fe__c: member.Iron,
                    Manganese_Mn__c: member.Manganese,
                    Organic_Carbon_SOC__c: member.OrganicCarbon,
                    Organic_Matter__c: member.OrganicMatter,
                    Sulphur_S__c: member.Sulphur,
                    PH__c: member.ph,
                    Zinc_Zn__c: member.Zinc,
                    Soil_Depth__c: member.SoilDepth,
                    Soil_Health_Index__c: member.SoilHealthIndex,
                    DAP__c: member.dap,
                    MOP_1__c: member.MOP1,
                    Urea_1__c: member.Urea1,
                    SSP__c: member.ssp,
                    MOP_2__c: member.MOP2,
                    Urea_2__c: member.Urea2,
                    TSP__c: member.Tsp,
                    MOP_3__c: member.MOP3,
                    Urea_3__c: member.Urea3
                };

                // Only add Id if it's valid
                if (cardId) {
                    record.Id = cardId;
                }

                return record;
            });
        console.log("recordsToSave=======>>>>"+recordsToSave);
        
        updateSoilHealthCards({ soilCards: recordsToSave })
            .then(() => {
                debugger;
                this.dispatchEvent(new ShowToastEvent({
                    title: 'Success',
                    message: 'Soil Health Cards saved successfully.',
                    variant: 'success'
                }));
                this.getData(); 
                this.handleClose();
            //  this.dispatchEvent(new CloseActionScreenEvent('close'));
            })
            .catch(error => {
                console.error('Save error:', error);
                this.dispatchEvent(new ShowToastEvent({
                    title: 'Error',
                    message: error.body?.message || 'Error saving records',
                    variant: 'error'
                }));
            });
           
    }
    handleClose() {
        this.dispatchEvent(new CloseActionScreenEvent());
        this.dispatchEvent(new CustomEvent('close'));

    }

    get selectedRows() {
        return this.paginatedData.filter(member => this.selectedRowIds.has(member.id));
    }
    get isFirstPage() {
    return this.currentPage === 1;
    }

    get isLastPage() {
        return this.currentPage === this.totalPages;
    }


}