import { LightningElement,track,wire,api } from 'lwc';
import { CloseActionScreenEvent } from 'lightning/actions';
export default class FertilizerDosageCalculator extends LightningElement {
    @track fertilizerOptions = [{'label': 'DAP',
                                  'value': 'DAP'},
                                {'label': 'TSP',
                                  'value': 'TSP'},
                                {'label': 'SSP',
                                      'value': 'SSP'}
                                ];
    @track selectedFertilizer= '';                      
    @track nitrogen 
    @track nitrogenFertilizer
    @track phosphorusFertilizer
    @track phosphorus 
    @track potassiumFertilizer
    @track potassium 
    @track calculatedNitrogen;
    @track calculatedPhosphorus;
    @track calculatedPotassium;
    @track showResults = true;
     @api hideCloseButton = false;

    handleInputChange(event){
        debugger;
        const field = event.target.dataset.id
        //const value = event.target.value;
        debugger
        if(field === 'nitrogen' ){
            this.nitrogen = event.target.value;
          
           
        }
        else if(field === 'phosphorus'){
            this.phosphorus = event.target.value;
            
            console.log("phosphorus value====>"+this.phosphorus);

        }
        else if(field === 'potassium'){
            this.potassium = event.target.value;  
            console.log("potassium value====>"+this.potassium);
        }
        else if(field === 'selectedFertilizer'){            
            this.selectedFertilizer = event.target.value;
        }
        console.log("selected fertilizer===>"+this.selectedFertilizer)
        if(this.phosphorus != null && this.selectedFertilizer != null && this.nitrogen != null && this.potassium != null){
            if (this.selectedFertilizer ==='DAP'){
            console.log("selected fertilizer===>"+this.selectedFertilizer)
            console.log("nitrogen value====>"+this.nitrogen);
            console.log("phosphorus value====>"+this.phosphorus);
            console.log("potassium value====>"+this.potassium);
            const nutrientValueforNitrogendap = parseInt(this.nitrogen) - (parseInt(this.phosphorus) * 0.18);
            this.nitrogenNutrientSupplied = nutrientValueforNitrogendap ? `${nutrientValueforNitrogendap} kg N` : '0 kg N';
            const phosphorusValue = parseInt(this.phosphorus);
            const nitrogenFromDAP = phosphorusValue * 0.18;
            const phosphorusFormatted = `${phosphorusValue} kg P₂O₅`;  // P₂O₅ using Unicode subscripts
            const nitrogenFormatted = `${nitrogenFromDAP.toFixed(2)} kg N`;




            //const phosphorusNutrientSupplieddap = parseInt(this.phosphorus) + (parseInt(this.phosphorus) * 0.18);
            this.phosphorusNutrientSupplied = `${phosphorusFormatted} + ${nitrogenFormatted}`;
            const potassiumNutrientSupplieddap = parseInt(this.potassium);
            this.potassiumNutrientSupplied =  potassiumNutrientSupplieddap ? `${potassiumNutrientSupplieddap} kg K₂O` : '0 kg K₂O';
            const phosphorusHectartocal = Math.round((parseInt(this.phosphorus) * 100) / 46);
            this.phosphorusHectar = phosphorusHectartocal ? `${phosphorusHectartocal} kg/ha` : '0 kg/ha';
            const phosphorusKgAcretocal = Math.round(phosphorusHectartocal / 2.47);
            this.phosphorusKgAcre = phosphorusKgAcretocal ? `${Math.round(phosphorusKgAcretocal * 100) / 100} kg/acre` : '0 kg/acre';
            const remainingNitrogen = parseInt(this.nitrogen) - (phosphorusHectartocal * 0.18);
            const nitrogenHectartoCal = Math.round((remainingNitrogen * 100) / 46);
            this.nitrogenHectar = nitrogenHectartoCal ? `${nitrogenHectartoCal} kg/ha` : '0 kg/ha';
            const nitrogenKgAcretoCal = Math.round(nitrogenHectartoCal / 2.47);
            this.nitrogenKgAcre =  nitrogenKgAcretoCal ? `${Math.round(nitrogenKgAcretoCal * 100) / 100} kg/acre` : '0 kg/acre';
            const potassiumHectartoCal = Math.round((this.potassium * 100 )/60);
            this.potassiumHectar = potassiumHectartoCal ? `${potassiumHectartoCal} kg/ha` : '0 kg/ha';
            const potassiumKgAcretocal = Math.round(potassiumHectartoCal / 2.47);
            this.potassiumKgAcre = potassiumKgAcretocal ? `${potassiumKgAcretocal} kg/acre` : '0 kg/acre';
            }
            if(this.selectedFertilizer ==='TSP'){
            console.log("selected fertilizer===>"+this.selectedFertilizer)
            console.log("nitrogen value====>"+this.nitrogen);
            console.log("phosphorus value====>"+this.phosphorus);
            console.log("potassium value====>"+this.potassium);
            const nutrientValueforNitrogentsp = this.nitrogen;
            this.nitrogenNutrientSupplied = nutrientValueforNitrogentsp ? `${nutrientValueforNitrogentsp} kg N` : '0 kg N';
            const nutrientValueforphosphoroustsp = this.phosphorus;
            this.phosphorusNutrientSupplied = nutrientValueforphosphoroustsp ? `${nutrientValueforphosphoroustsp} kg P₂O₅` : '0 kg P₂O₅'; 
            const potassiumNutrientSuppliedtsp  = this.potassium;
            this.potassiumNutrientSupplied = potassiumNutrientSuppliedtsp ? `${potassiumNutrientSuppliedtsp} kg K₂O` : '0 K₂O';
            const phosphorusHectartocaltsp = Math.round((parseInt(this.phosphorus) * 100) / 46);
            this.phosphorusHectar = phosphorusHectartocaltsp ? `${phosphorusHectartocaltsp} kg/ha` : '0 kg/ha';
            const phosphorusKgAcretocaltsp = Math.round(phosphorusHectartocaltsp / 2.47);
            this.phosphorusKgAcre = phosphorusKgAcretocaltsp ? `${Math.round(phosphorusKgAcretocaltsp * 100) / 100} kg/acre` : '0 kg/acre';
            //const remainingNitrogen = parseInt(this.nitrogen) - (phosphorusHectartocal * 0.18);
            const nitrogenHectartoCaltsp = Math.round((this.nitrogen * 100) / 46);
            this.nitrogenHectar = nitrogenHectartoCaltsp ? `${nitrogenHectartoCaltsp} kg/ha` : '0 kg/ha';
            const nitrogenKgAcretoCaltsp = Math.round(nitrogenHectartoCaltsp / 2.47);
            this.nitrogenKgAcre =  nitrogenKgAcretoCaltsp ? `${Math.round(nitrogenKgAcretoCaltsp * 100) / 100} kg/acre` : '0 kg/acre';
            const potassiumHectartoCaltsp = Math.round((this.potassium * 100 )/60);
            this.potassiumHectar = potassiumHectartoCaltsp ? `${potassiumHectartoCaltsp} kg/ha` : '0 kg/ha';
            const potassiumKgAcretocaltsp= Math.round(potassiumHectartoCaltsp / 2.47);
            this.potassiumKgAcre = potassiumKgAcretocaltsp ? `${potassiumKgAcretocaltsp} kg/acre` : '0 kg/acre';
            }
            if(this.selectedFertilizer ==='SSP'){
            console.log("nitrogen value====>"+this.nitrogen);
            console.log("phosphorus value====>"+this.phosphorus);
            console.log("potassium value====>"+this.potassium);
            const nutrientValueforNitrogenssp = this.nitrogen;
            console.log("nitrogen value====>"+this.nitrogen);
            console.log("selected fertilizer===>"+this.selectedFertilizer)
            
            this.nitrogenNutrientSupplied = nutrientValueforNitrogenssp ? `${nutrientValueforNitrogenssp} kg N` : '0 kg N'; 
            const nutrientValueforphosphorousssp = this.phosphorus;
            this.phosphorusNutrientSupplied = nutrientValueforphosphorousssp ? `${nutrientValueforphosphorousssp} kg P₂O₅` : '0 kg P₂O₅'; 
            const potassiumNutrientSuppliedssp  = this.potassium;
            this.potassiumNutrientSupplied = potassiumNutrientSuppliedssp ? `${potassiumNutrientSuppliedssp} kg K₂O` : '0 kg K₂O'; 
            const phosphorusHectartocalssp = Math.round((parseInt(this.phosphorus) * 100) / 16);
            this.phosphorusHectar = phosphorusHectartocalssp ? `${phosphorusHectartocalssp} kg/ha` : '0 kg/ha';
            const phosphorusKgAcretocalssp = Math.round(phosphorusHectartocalssp / 2.47);
            this.phosphorusKgAcre = phosphorusKgAcretocalssp ? `${Math.round(phosphorusKgAcretocalssp * 100) / 100} kg/acre` : '0 kg/acre';
            //const remainingNitrogen = parseInt(this.nitrogen) - (phosphorusHectartocal * 0.18);
            const nitrogenHectartoCalssp = Math.round((this.nitrogen * 100) / 46);
            this.nitrogenHectar = nitrogenHectartoCalssp ? `${nitrogenHectartoCalssp} kg/ha` : '0 kg/ha';
            const nitrogenKgAcretoCalssp = Math.round(nitrogenHectartoCalssp / 2.47);
            this.nitrogenKgAcre =  nitrogenKgAcretoCalssp ? `${Math.round(nitrogenKgAcretoCalssp * 100) / 100} kg/acre` : '0 kg/acre';
            const potassiumHectartoCalssp = Math.round((this.potassium * 100 )/60);
            this.potassiumHectar = potassiumHectartoCalssp ? `${potassiumHectartoCalssp} kg/ha` : '0 kg/ha';
            const potassiumKgAcretocalssp= Math.round(potassiumHectartoCalssp / 2.47);
            this.potassiumKgAcre = potassiumKgAcretocalssp ? `${potassiumKgAcretocalssp} kg/acre` : '0 kg/acre';


            }


        }
       
        
    }     
                    
    // handlefertilizer(event) {
    //     debugger;
    //     this.selectedFertilizer = event.detail.value;
    //     console.log('Selected Fertilizer:', this.selectedFertilizer);
    //     if (this.selectedFertilizer == 'DAP'){
        // console.log("nitrogen value====>"+this.nitrogen);
        // console.log("phosphorus value====>"+this.phosphorus);
        // console.log("potassium value====>"+this.potassium);
        // const nutrientValueforNitrogendap = parseInt(this.nitrogen) - (parseInt(this.phosphorus) * 0.18);
        // this.nitrogenNutrientSupplied = nutrientValueforNitrogendap ? `${nutrientValueforNitrogendap} kg` : '0 kg';
        // const phosphorusNutrientSupplieddap = parseInt(this.phosphorus) + (parseInt(this.phosphorus) * 0.18);
        // this.phosphorusNutrientSupplied = phosphorusNutrientSupplieddap ? `${phosphorusNutrientSupplieddap} kg` : '0 kg';
        // const potassiumNutrientSupplieddap = parseInt(this.potassium);
        // this.potassiumNutrientSupplied =  potassiumNutrientSupplieddap ? `${potassiumNutrientSupplieddap} kg` : '0 kg';
    //     }     
    //     if(this.selectedFertilizer =='TSP'){
    //     console.log("nitrogen value====>"+this.nitrogen);
    //     console.log("phosphorus value====>"+this.phosphorus);
    //     console.log("potassium value====>"+this.potassium);
    //     const nutrientValueforNitrogentsp = this.nitrogen;
    //     console.log("nitrogen value====>"+this.nitrogen);
    //     this.nitrogenNutrientSupplied = nutrientValueforNitrogentsp ? `${nutrientValueforNitrogentsp} kg` : '0 kg'; 
    //     const nutrientValueforphosphoroustsp = this.phosphorus;
    //     this.phosphorusNutrientSupplied = nutrientValueforphosphoroustsp ? `${nutrientValueforphosphoroustsp} kg` : '0 kg'; 
    //     const potassiumNutrientSuppliedtsp  = this.potassium;
    //     this.potassiumNutrientSupplied = potassiumNutrientSuppliedtsp ? `${potassiumNutrientSuppliedtsp} kg` : '0 kg'; 
    //     }
        // if(this.selectedFertilizer =='SSP'){
        // console.log("nitrogen value====>"+this.nitrogen);
        // console.log("phosphorus value====>"+this.phosphorus);
        // console.log("potassium value====>"+this.potassium);
        // const nutrientValueforNitrogenssp = this.nitrogen;
        // console.log("nitrogen value====>"+this.nitrogen);
        // this.nitrogenNutrientSupplied = nutrientValueforNitrogenssp ? `${nutrientValueforNitrogenssp} kg` : '0 kg'; 
        // const nutrientValueforphosphorousssp = this.phosphorus;
        // this.phosphorusNutrientSupplied = nutrientValueforphosphorousssp ? `${nutrientValueforphosphorousssp} kg` : '0 kg'; 
        // const potassiumNutrientSuppliedssp  = this.potassium;
        // this.potassiumNutrientSupplied = potassiumNutrientSuppliedssp ? `${potassiumNutrientSuppliedssp} kg` : '0 kg'; 
        // }

    // }
    
    get isCalculateDisabled() {
        return !(this.nitrogen && this.phosphorus && this.potassium);
    }
 
    // handleCalculate() {
    //     debugger;
    //     // Dummy calculation for example; replace with real logic
  

    //     //.showResults = true;
    // }
      
    handleClose() {
        debugger;
        this.dispatchEvent(new CloseActionScreenEvent());
        const closeEvent = new CustomEvent('cancel');
        const closeEvent1 = new CustomEvent('close');
        this.dispatchEvent(closeEvent1);
        this.dispatchEvent(closeEvent);
    }
}