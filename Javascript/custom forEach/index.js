

    var className = document.getElementsByClassName('className');

    function customForEach(item, callback) {
        for (let i = 0; i < item.length; i++) {
            callback(item[i], i);
        }
    }

    customForEach(className, function(element, index) {
        console.log(element);
        console.log(index);
    });
