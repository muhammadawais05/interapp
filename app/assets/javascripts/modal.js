// var modal = document.getElementById("myModal");
// var btn = document.getElementById("myBtn");
// var span = document.getElementsByClassName("close")[0];
// btn.onclick = function() {
//   modal.style.display = "block";
// }
// span.onclick = function() {
//   modal.style.display = "none";
// }
// window.onclick = function(event) {
//   if (event.target == modal) {
//     modal.style.display = "none";
//   }
// }

window.onload = function () {
  var value = $("#balance-2").attr("value");
  var value1 = $("#balance-modal").attr("value");
  if (value1 == "true") {
    $("#balance-modal").modal("show");
    $("#balance-2").modal("hide");
  } else if (value == "true") {
    $("#balance-2").modal("show");
    $("#balance-modal").modal("hide");
  }
};

$(document).ready(function () {
  $("#creator").click(function (e) {
    var val = $("#campaign-modal").attr("value");
    if (val == "false") {
      e.preventDefault();
      $("#campaign-modal").modal({ show: true, backdrop: "static", keyboard: true });
    }
  });
});

$(document).ready(function () {
  $(".project-index-image").click(function (e) {
    const imgPath = e.target.style.backgroundImage.slice(4, -1).replace(/"/g, "");
    $("#scan-img").css({
        "background-image": "url(" + imgPath + ")",
        'background-size': '100% 100%',
      });
    $("#img-scan-modal").modal({ show: true, backdrop: "static", keyboard: true });
  });
});

$(document).ready(function(){
    $("#planModal").modal({ show: true, backdrop: "static", keyboard: true });
});

$(document).ready(function(){
    $("#welcomeModal").modal({ show: true, backdrop: "static", keyboard: true });
});

$(document).ready(function(){
  $(".close_modal").click(function (e) {
  window.location = '/users/id/settings'
  });
});

$(document).ready(function(){
  var url = $("#welcome-video").attr('src');
  $("#welcomeModal").on('hide.bs.modal', function(){
      $("#welcome-video").attr('src', '');
  });
  $("#welcomeModal").on('show.bs.modal', function(){
      $("#welcome-video").attr('src', url);
  });
});