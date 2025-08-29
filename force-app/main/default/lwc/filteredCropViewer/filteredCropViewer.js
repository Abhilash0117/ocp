import { LightningElement, track } from 'lwc';
import getStateDistrictMap from '@salesforce/apex/FilteredCropFetcher.getStateDistrictMap';
import fetchAndUpsertCropData from '@salesforce/apex/FilteredCropFetcher.fetchAndUpsertCropData';
import getCropData from '@salesforce/apex/FilteredCropFetcher.getCropData';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class FilteredCropViewer extends LightningElement {
    @track stateDistrictMap = {};
    @track filteredStateOptions = [];
    @track filteredDistrictOptions = [];
    @track cropData = [];

    stateInput = '';
    districtInput = '';
    selectedState = '';
    selectedDistrict = '';
    loading = false;
    showStateSuggestions = false;
    showDistrictSuggestions = false;
    showModal = false;
    disableView = true;

    @track sortBy;
    @track sortDirection;

    columns = [
    { label: 'Crop Name', fieldName: 'Name', sortable: true },
    { label: 'Market', fieldName: 'Market__c', sortable: true },
    { label: 'Variety', fieldName: 'Variety__c', sortable: true },
    { label: 'Min Price', fieldName: 'Min_Price__c', type: 'currency', sortable: true },
    { label: 'Max Price', fieldName: 'Max_Price__c', type: 'currency', sortable: true },
    { label: 'Modal Price', fieldName: 'Modal_Price__c', type: 'currency', sortable: true },
    { label: 'Last Modified', fieldName: 'LastModifiedDate', type: 'date', sortable: true,
      typeAttributes: {
          day: 'numeric', month: 'short', year: 'numeric',
          hour: '2-digit', minute: '2-digit', hour12: true
      }
    }
];


    connectedCallback() {
        getStateDistrictMap()
            .then(data => {
                this.stateDistrictMap = data;
            })
            .catch(error => {
                this.showToast('Error', 'Failed to load metadata.', 'error');
                console.error(error);
            });

        // Use this.template for adding event listener to avoid document-wide issues
        this.template.addEventListener('click', this.handleOutsideClick);
    }

    disconnectedCallback() {
        this.template.removeEventListener('click', this.handleOutsideClick);
    }

    handleOutsideClick = (event) => {
        const target = event.target;
        // Check if the click happened outside the component
        if (target && !this.template.contains(target)) {
            this.showStateSuggestions = false;
            this.showDistrictSuggestions = false;
        }
    };

    handleStateInput(event) {
        this.stateInput = event.target.value;
        this.filteredStateOptions = Object.keys(this.stateDistrictMap)
            .filter(state => state.toLowerCase().includes(this.stateInput.toLowerCase()));
        this.showStateSuggestions = true;
    }

    handleDistrictInput(event) {
        this.districtInput = event.target.value;
        const districts = this.stateDistrictMap[this.selectedState] || [];
        this.filteredDistrictOptions = districts.filter(d =>
            d.toLowerCase().includes(this.districtInput.toLowerCase()));
        this.showDistrictSuggestions = true;
    }

    selectState(event) {
        const selected = event.currentTarget.dataset.value;
        this.selectedState = selected;
        this.stateInput = selected;
        this.filteredStateOptions = [];
        this.showStateSuggestions = false;

        this.districtInput = '';
        this.selectedDistrict = '';
        this.filteredDistrictOptions = [];
    }

    selectDistrict(event) {
        const selected = event.currentTarget.dataset.value;
        this.selectedDistrict = selected;
        this.districtInput = selected;
        this.filteredDistrictOptions = [];
        this.showDistrictSuggestions = false;
    }

    async handleSearch() {
        this.loading = true;
        try {
            await fetchAndUpsertCropData({
                stateName: this.selectedState,
                districtName: this.selectedDistrict
            });
            this.disableView = false;
            this.showToast('Success', 'Crop records upserted successfully.', 'success');
        } catch (error) {
            this.showToast('Error', 'Failed to upsert crop records.', 'error');
            console.error(error);
        } finally {
            this.loading = false;
        }
    }

    async handleViewDetails() {
        this.loading = true;
        try {
            const result = await getCropData({
                state: this.selectedState,
                district: this.selectedDistrict
            });
            this.cropData = result;
            this.showModal = true;
        } catch (error) {
            this.showToast('Error', 'Failed to fetch crop data.', 'error');
            console.error(error);
        } finally {
            this.loading = false;
        }
    }

    closeModal() {
        this.showModal = false;
    }

    handleSort(event) {
        this.sortBy = event.detail.fieldName;
        this.sortDirection = event.detail.sortDirection;
        this.sortData(this.sortBy, this.sortDirection);
    }

    sortData(fieldName, direction) {
        const cloneData = [...this.cropData];
        cloneData.sort((a, b) => {
            let val1 = a[fieldName] || '';
            let val2 = b[fieldName] || '';
            return direction === 'asc'
                ? (val1 > val2 ? 1 : -1)
                : (val1 < val2 ? 1 : -1);
        });
        this.cropData = cloneData;
    }

    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({
            title,
            message,
            variant
        }));
    }

    get isDistrictDisabled() {
        return !this.selectedState;
    }

    get disableSearch() {
        return !(this.selectedState && this.selectedDistrict);
    }
}