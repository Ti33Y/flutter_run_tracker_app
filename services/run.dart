class Run{
  String? id;
  String? created;
  String? runWhere;
  String? runPerson;
  int? runDistance;
  String? runImageURL;


  Run({
    this.id,
    this.created,
    this.runWhere,
    this.runPerson,
    this.runDistance,
    this.runImageURL,
  });

  factory Run.formJson(Map<String,dynamic>json) => Run(
    
  );
}  