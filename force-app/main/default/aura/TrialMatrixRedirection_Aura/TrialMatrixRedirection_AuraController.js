({
    doInit : function(component, event, helper) {
    var recordId = component.get("v.recordId");
    var url = '/lightning/n/Trial_Matrix_Viewer?c__recordId=' + recordId; //Trial_Matrix_Viewer- it is lightning page tab api name 
    var navEvt = $A.get("e.force:navigateToURL");
        navEvt.setParams({
            "url": url
        });
        navEvt.fire();
    $A.get("e.force:closeQuickAction").fire();
}

})