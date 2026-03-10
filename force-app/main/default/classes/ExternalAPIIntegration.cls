//POST

public class ExternalAPIIntegration {

    public static HttpResponse makePostCallout() {
      
        Http http = new Http();


        HttpRequest request = new HttpRequest();
        
        
        request.setEndpoint('https://api.restful-api.dev/objects'); 
        
       
        request.setMethod('POST');

        
        request.setHeader('Content-Type', 'application/json;charset=UTF-8');
        
        
        String requestBody = '{"name": "Apple MacBook Pro 16", "data": { "year": 2019, "price": 1849.99, "CPU model": "Intel Core i9", "Hard disk size": "1 TB"}}';
        request.setBody(requestBody);

        
        request.setTimeout(60000);//60 seconds
        
        HttpResponse response = http.send(request);

        
        if (response.getStatusCode() == 200 || response.getStatusCode() == 201) {
            
            System.debug('Response Body: ' + response.getBody());

        } else {

            System.debug('Callout failed with status code: ' + response.getStatusCode());
            System.debug('Response Body: ' + response.getBody());
            
        }
        
        return response;
    }
}