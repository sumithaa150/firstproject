public with sharing class CatFactController {
    public class CatFactResponse {
        public String fact;
        public Integer length;
    }

    @AuraEnabled
    public static String getCatFact() {
        HttpRequest req = new HttpRequest();
        req.setEndpoint('callout:CatFactAPI/fact');
        req.setMethod('GET');

        Http http = new Http();
        HttpResponse res = http.send(req);

        if (res.getStatusCode() == 200) {
            CatFactResponse result = (CatFactResponse) JSON.deserialize(res.getBody(), CatFactResponse.class);
            return result.fact;
        } else {
            throw new AuraHandledException('Failed to get cat fact: ' + res.getStatus());
        }
    }
}