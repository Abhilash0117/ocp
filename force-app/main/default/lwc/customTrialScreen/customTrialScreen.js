import { LightningElement, track ,wire} from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getFarmlands from '@salesforce/apex/CustomTrialScreen_Controller.getAllFarmlands';
import saveTrialWithMembers from '@salesforce/apex/CustomTrialScreen_Controller.saveTrialWithMembers';


export default class CustomTrialScreen extends NavigationMixin(LightningElement) {
  @track showTrialForm = true;
  @track showFarmlands = false;
  @track farmlandData = [];
  @track filteredFarmlandData = [];
  @track paginatedFarmlands = [];
  @track selectedFarmlandIds = new Set();
  @track farmerFilter = '';
  @track cityFilter = '';
  @track trialRecord = {};
  @track currentPage = 1;
  @track isSaving = false;
  @track type = '';
  @track status = 'New';
  @track endDate = '';
 

 

  pageSize = 10;

  columns = [
    { label: 'S.No', fieldName: 'serialNumber', type: 'number', initialWidth: 80 },
    { label: 'Name', fieldName: 'Name' },
    { label: 'Farmer', fieldName: 'FarmerName', type: 'text' },
    { label: 'Street', fieldName: 'Street', type: 'text' },
    { label: 'City', fieldName: 'City', type: 'text' },
    { label: 'State', fieldName: 'StateCode', type: 'text' },
    { label: 'Postal Code', fieldName: 'PostalCode', type: 'text' },
    { label: 'Country', fieldName: 'CountryCode', type: 'text' }
  ];

  connectedCallback() {
    const today = new Date().toISOString().split('T')[0];
    this.trialRecord['Start_Date__c'] = today;
  }

handleInputChange(event) {
  const field = event.target.fieldName;
  const value = event.detail.value;

  if (field === 'Type__c') {
    this.type = value;
  } else if (field === 'Status__c') {
    this.status = value;
  } else if (field === 'End_Date__c') {
    this.endDate = value;
  }

  this.trialRecord[field] = value;
}



  handleNext() {
    this.showTrialForm = false;
    this.showFarmlands = true;

    getFarmlands()
      .then(result => {
        let index = 1;
        this.farmlandData = result.map(row => ({
          ...row,
          serialNumber: index++,
          FarmerName: row.Farmer__r ? row.Farmer__r.Name : '',
          Street: row.Address__Street__s || '',
          City: row.Address__City__s || '',
          StateCode: row.Address__StateCode__s || '',
          PostalCode: row.Address__PostalCode__s || '',
          CountryCode: row.Address__CountryCode__s || ''
        }));

        this.applyFilters();
        this.currentPage = 1;
        this.updatePagination();
      })
      .catch(error => {
        this.dispatchEvent(new ShowToastEvent({
          title: 'Error loading farmlands',
          message: error.body?.message || error.message,
          variant: 'error'
        }));
      });
  }

 applyFilters() {
  const farmerFilterValue = this.farmerFilter?.toLowerCase() || '';
  const cityFilterValue = this.cityFilter?.toLowerCase() || '';

  if (!farmerFilterValue && !cityFilterValue) {
    this.filteredFarmlandData = [...this.farmlandData];
  } else {
    this.filteredFarmlandData = this.farmlandData.filter(row => {
      const farmerName = row.FarmerName?.toLowerCase() || '';
      const city = row.City?.toLowerCase() || '';
      return (
        farmerName.includes(farmerFilterValue) &&
        city.includes(cityFilterValue)
      );
    });
  }

  this.currentPage = 1;
  this.updatePagination();
}


  updatePagination() {
    const start = (this.currentPage - 1) * this.pageSize;
    const end = start + this.pageSize;
    this.paginatedFarmlands = this.filteredFarmlandData.slice(start, end);
  }

 handleRowSelection(event) {
  const currentSelectedRows = event.detail.selectedRows;
  const currentPageIds = this.paginatedFarmlands.map(row => row.Id);

  const currentSelectedIds = new Set(currentSelectedRows.map(row => row.Id));

  currentPageIds.forEach(id => {
    if (this.selectedFarmlandIds.has(id) && !currentSelectedIds.has(id)) {
      this.selectedFarmlandIds.delete(id);
    }
  });

  currentSelectedIds.forEach(id => this.selectedFarmlandIds.add(id));
}


  handleBack() {
    this.showTrialForm = true;
    this.showFarmlands = false;
  }

  handleCancel() {
    this[NavigationMixin.Navigate]({
      type: 'standard__objectPage',
      attributes: {
        objectApiName: 'Trial__c',
        actionName: 'list'
      },
      state: { filterName: 'Recent' }
    });
  }

  handleError(event) {
    const error = event.detail;
    this.dispatchEvent(new ShowToastEvent({
      title: 'Error creating record',
      message: error.message || 'Unknown error',
      variant: 'error'
    }));
  }

  handleSave() {
    this.isSaving = true;
    setTimeout(() => {
      const trial = { ...this.trialRecord };

      saveTrialWithMembers({ trialRecord: trial, farmlandIds: Array.from(this.selectedFarmlandIds)})
        .then(trialId => {
          this.dispatchEvent(new ShowToastEvent({
            title: 'Success',
            message: 'Trial saved successfully!',
            variant: 'success'
          }));

            this.dispatchEvent(new CustomEvent('trialcreated', {
              detail: { trialId: trialId }
            }));

          this[NavigationMixin.Navigate]({
            type: 'standard__recordPage',
            attributes: {
              recordId: trialId,
              objectApiName: 'Trial__c',
              actionName: 'view'
            }
          });
        })
        .catch(error => {
          this.dispatchEvent(new ShowToastEvent({
            title: 'Error',
            message: error.body?.message || error.message,
            variant: 'error'
          }));
        })
        .finally(() => {
          this.isSaving = false;
        });
    }, 3000);
  }

  get cardTitle() {
    return this.showTrialForm ? 'New Trial' : 'Farmland Records';
  }

  get hasPrevious() {
    return this.currentPage > 1;
  }

  get hasNext() {
    return this.currentPage < Math.ceil(this.filteredFarmlandData.length / this.pageSize);
  }

  handlePrevious() {
    if (this.hasPrevious) {
      this.currentPage--;
      this.updatePagination();
    }
  }

  handleNextPage() {
    if (this.hasNext) {
      this.currentPage++;
      this.updatePagination();
    }
  }

  get disablePrevious() {
    return this.currentPage <= 1;
  }

  get disableNext() {
    return this.currentPage >= Math.ceil(this.filteredFarmlandData.length / this.pageSize);
  }

  handleFaramlandsCancel() {
    this[NavigationMixin.Navigate]({
      type: 'standard__objectPage',
      attributes: {
        objectApiName: 'Trial__c',
        actionName: 'list'
      },
      state: { filterName: 'Recent' }
    });
  }

handleFarmerFilterChange(event) {
  const value = event.target.value.toLowerCase();
  clearTimeout(this.farmerDebounceTimeout);
  this.farmerDebounceTimeout = setTimeout(() => {
    this.farmerFilter = value;
    this.applyFilters();
  }, 300);
}

 handleCityFilterChange(event) {
  const value = event.target.value.toLowerCase(); 
  clearTimeout(this.cityDebounceTimeout);
  this.cityDebounceTimeout = setTimeout(() => {
    this.cityFilter = value;
    this.applyFilters();
  }, 300);
}
  get selectedRowIdsForCurrentPage() {
  return this.paginatedFarmlands
    .map(row => row.Id)
    .filter(id => this.selectedFarmlandIds.has(id));
}
get totalRecords() {
  return this.filteredFarmlandData.length;
}

get totalPages() {
  return Math.ceil(this.totalRecords / this.pageSize);
}



}