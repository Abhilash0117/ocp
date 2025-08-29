({
    doRedirect : function(component, event, helper) {
        const recordId = component.get("v.recordId");

        const navService = component.find("navService");
        const pageReference = {
            type: "standard__navItemPage",
            attributes: {
                apiName: "Trial_Matrix_Viewer"
            },
            state: {
                c__recordId: recordId
            }
        };

        navService.navigate(pageReference, true);
    }
})