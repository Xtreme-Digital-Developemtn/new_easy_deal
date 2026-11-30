import '../../../../main_imports.dart';
import '../../data/models/faqs_model.dart';
import '../../data/repos/faqs_repo.dart';
import 'faqs_states.dart';

class FAQsCubit extends Cubit<FAQsStates> {
  FAQsCubit(this.faQsRepo) : super(FAQsInitState());

  FAQsRepo? faQsRepo;

  static FAQsCubit get(context) => BlocProvider.of(context);

  FaqsModel? faqsModel;

  /// Static questions used while the FAQs API is disabled.
  static final List<Data> _staticFaqs = [
    Data(
      id: 1,
      sortOrder: 1,
      question: Question(
        ar: "كيف يمكنني إضافة إعلان عقاري على Easy Deal؟",
        en: "How can I add a property listing on Easy Deal?",
      ),
      answer: Answer(
        ar: "سجل الدخول ثم اختر «أضف إعلانك مجاناً» وأدخل بيانات عقارك.",
        en: "Sign in, choose \"Add your listing for free\", then enter your property details.",
      ),
    ),
    Data(
      id: 2,
      sortOrder: 2,
      question: Question(
        ar: "هل التسجيل وإضافة الإعلانات مجانيان؟",
        en: "Are registration and adding listings free?",
      ),
      answer: Answer(
        ar: "نعم، تسجيل الدخول وإضافة ونشر الإعلانات مجانيان.",
        en: "Yes, signing up and adding or publishing listings are both free.",
      ),
    ),
    Data(
      id: 3,
      sortOrder: 3,
      question: Question(
        ar: "كيف أرسل طلباً إلى وسيط عقاري؟",
        en: "How do I send a request to a real estate broker?",
      ),
      answer: Answer(
        ar: "اختر نوع الطلب من قائمة الخدمات وأدخل متطلباتك العقارية.",
        en: "Pick the request type from the services list and enter your property requirements.",
      ),
    ),
    Data(
      id: 4,
      sortOrder: 4,
      question: Question(
        ar: "كيف أنضم كمطور؟",
        en: "How do I join as a developer?",
      ),
      answer: Answer(
        ar: "اختر «انضم كمطور» من قائمة الخدمات لبدء تسجيل بياناتك.",
        en: "Choose \"Join as a developer\" from the services list to start registering your details.",
      ),
    ),
  ];

  /// Safe, ordered view of the questions.
  List<Data> get faqs {
    final items = List<Data>.from(faqsModel?.data ?? const <Data>[]);
    items.sort(
      (a, b) => (a.sortOrder ?? 0).compareTo(b.sortOrder ?? 0),
    );
    return items;
  }

  /// The API call is disabled for now; the list is served statically.
  Future<void> getAllFaqs() async {
    faqsModel = FaqsModel(
      status: "success",
      message: "",
      data: List<Data>.from(_staticFaqs),
    );
    emit(GetAllFAQsSuccessState(faqsModel!));
  }

  // ---- API version (kept for when the endpoint is re-enabled) ----
  // Future<void> getAllFaqs() async {
  //   emit(GetAllFAQsLoadingState());
  //   var result = await faQsRepo!.getAllFaqs();
  //   return result.fold(
  //     (failure) => emit(GetAllFAQsErrorState(failure.errMessage)),
  //     (data) {
  //       faqsModel = data;
  //       emit(GetAllFAQsSuccessState(data));
  //     },
  //   );
  // }
}
