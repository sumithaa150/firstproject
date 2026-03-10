import { LightningElement, track } from 'lwc';
import createAccount from '@salesforce/apex/RegisterFormController.createAccount';
 
export default class RegisterForm extends LightningElement {
 
    firstName;
    lastName;
    phone;
    country;
    rating;
 
    accountId;
 
    @track apiResponseList = [];
 
    countryOptions = [
        { label: 'India', value: 'India' },
        { label: 'USA', value: 'USA' },
        { label: 'Australia', value: 'Australia' },
        { label: 'Canada', value: 'Canada' },
        { label: 'UK', value: 'UK' }
    ];
 
    ratingOptions = [
        { label: 'Hot', value: 'Hot' },
        { label: 'Warm', value: 'Warm' },
        { label: 'Cold', value: 'Cold' }
    ];
 
    handleChange(event) {
        this[event.target.name] = event.target.value;
    }
 
    handleSubmit() {
 
        createAccount({
            firstName: this.firstName,
            lastName: this.lastName,
            phone: this.phone,
            country: this.country,
            rating: this.rating
        })
        .then(result => {
 
            this.accountId = result.Id;
 
           if (result.API_Response__c) {
               this.apiResponseList = result.API_Response__c.split('\n')
            }
        })
        .catch(error => {
            console.error(error);
        });
    }
}