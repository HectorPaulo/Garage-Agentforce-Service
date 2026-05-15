public class CreateServiceRequestAction {
    
    @InvocableMethod(label='Create Service Request' description='Creates a service request and triggers AWS EventBridge')
    public static List<Response> execute(List<Request> requests) {
        List<Response> responses = new List<Response>();
        
        for(Request req : requests) {
            // ? This parts helps tye program to save the data in the DB
            Service_Request__c sr = new Service_Request__c();
            sr.Category__c = req.varCategory;
            sr.Brand__c = req.varBrand;
            sr.Model__c = req.varModel;
            sr.System__c = req.varSystem;
            sr.Symptom__c = req.varSymptom;
            sr.Issue_Location__c = req.varLocation;
            sr.Suggested_Solution__c = req.varSuggestedSolution;
            insert sr;
            
            // ? Disparar el evento hacia AWS EventBridge
            New_Diagnosis__e event = new New_Diagnosis__e();
            event.Category__c = req.varCategory;
            event.Brand__c = req.varBrand;
            event.Model__c = req.varModel;
            event.System__c = req.varSystem;
            event.Symptom__c = req.varSymptom;
            event.Location__c = req.varLocation;
            event.Suggested_Solution__c = req.varSuggestedSolution;
            EventBus.publish(event);
            
            // Responderle a la IA
            Response res = new Response();
            res.outcomeMessage = 'Success! Service Request created and sent to AWS Ohio.';
            responses.add(res);
        }
        return responses;
    }

    // Contrato de Entrada (Lo que la IA nos va a mandar)
    public class Request {
        @InvocableVariable(required=true description='Category') public String varCategory;
        @InvocableVariable(required=true description='Brand') public String varBrand;
        @InvocableVariable(required=true description='Model') public String varModel;
        @InvocableVariable(required=true description='System') public String varSystem;
        @InvocableVariable(required=true description='Symptom') public String varSymptom;
        @InvocableVariable(required=true description='Location') public String varLocation;
        @InvocableVariable(required=true description='Suggested Solution') public String varSuggestedSolution;
    }

    // Contrato de Salida
    public class Response {
        @InvocableVariable public String outcomeMessage;
    }
}