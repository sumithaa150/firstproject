import { LightningElement, track } from 'lwc';
import createProduct from '@salesforce/apex/ProductIntegrationController.createProduct';
 
export default class ProductApiForm extends LightningElement {
 
    name;
    year;
    price;
    cpuModel;
    hardDiskSize;
 
    @track responseData;
    @track errorMessage;
 
    handleName(event) {
        this.name = event.target.value;
    }
 
    handleYear(event) {
        this.year = event.target.value;
    }
 
    handlePrice(event) {
        this.price = event.target.value;
    }
 
    handleCPU(event) {
        this.cpuModel = event.target.value;
    }
 
    handleDisk(event) {
        this.hardDiskSize = event.target.value;
    }
 
    handleSubmit() {
 
        this.responseData = null;
        this.errorMessage = null;
 
        const requestWrapper = {
            name: this.name,
            data: {
                year: parseInt(this.year),
                price: parseFloat(this.price),
                cpuModel: this.cpuModel,
                hardDiskSize: this.hardDiskSize
            }
        };
 
        console.log('Request Wrapper:', JSON.stringify(requestWrapper));
 
        createProduct({
            requestJson: JSON.stringify(requestWrapper)
        })
        .then(result => {
            console.log('Response:', result);
            this.responseData = result;
        })
        .catch(error => {
            console.error(error);
            this.errorMessage = error.body.message;
        });
    }
 
    get formattedDate() {
        if (this.responseData?.createdAt) {
            return new Date(
                Number(this.responseData.createdAt)
            ).toLocaleString();
        }
        return '';
    }
}