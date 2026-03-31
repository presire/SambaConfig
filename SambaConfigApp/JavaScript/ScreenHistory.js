.pragma library

var ScreenHistory = function() {
    this.history = [];
    this.forwardHistory = [];
    this.currentIndex = -1;
};

ScreenHistory.prototype.push = function(index) {
    this.history = this.history.slice(0, this.currentIndex + 1);
    this.history.push(index);
    this.currentIndex++;
    this.forwardHistory = [];
};

ScreenHistory.prototype.back = function() {
    if (this.currentIndex > 0) {
        this.forwardHistory.unshift(this.history[this.currentIndex]);
        this.currentIndex--;
        return this.history[this.currentIndex];
    }
    return null;
};

ScreenHistory.prototype.forward = function() {
    if (this.forwardHistory.length > 0) {
        this.currentIndex++;
        this.history.push(this.forwardHistory.shift());
        return this.history[this.currentIndex];
    }
    return null;
};
