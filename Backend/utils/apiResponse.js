function success(data){
    return {status : "success" , data}
}

function error(message){
    return {status : "success" , message }
}

module.exports = {success,error}