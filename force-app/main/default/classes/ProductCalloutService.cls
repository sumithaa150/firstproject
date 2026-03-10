public with sharing class ProductCalloutService {

    public static HttpResponse sendProductRequest(String requestBody) {

        Http http = new Http();
        HttpRequest req = new HttpRequest();

        req.setEndpoint('https://api.restful-api.dev/objects');
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');
        req.setBody(requestBody);

        return http.send(req);
    }
}


