import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:who_we/constants/colorconstants.dart';
import 'package:who_we/modal/verificationModal.dart';
import 'package:who_we/utils/app_theme.dart';
import 'package:who_we/utils/buttonUtils.dart';
import 'package:who_we/utils/dialogUtils.dart';
import 'package:who_we/utils/newVerifyContainer.dart';
import 'package:who_we/view/newDashBoard.dart';
import 'package:who_we/view/newLoginSignup/loginSignUp.dart';
import 'package:who_we/view/pg/pg_details_view_screen.dart';
import 'package:who_we/view/pg/state_management/pg_detail_state.dart';
import 'package:who_we/view/verification/state_management/tenant_enquiries_state.dart';
import 'package:who_we/view/verification/verifyPreview.dart';
import 'package:who_we/widgets/customLoader.dart';

class TenantEnquiriesList extends ConsumerStatefulWidget {
  final bool isBottomMenu;
  final bool isLoggedIn;
  final VoidCallback? onBack;

  const TenantEnquiriesList(
      {Key? key,
      required this.isBottomMenu,
      this.isLoggedIn = true,
      this.onBack})
      : super(key: key);

  @override
  ConsumerState<TenantEnquiriesList> createState() =>
      _TenantEnquiriesListState();
}

class _TenantEnquiriesListState extends ConsumerState<TenantEnquiriesList> {
  String selectedValue = "All";

  final List<String> items = [
    "All",
    "Processing",
    "Query",
    "Accepted",
    "Rejected",
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _initializeData());
  }

  Future<void> _initializeData() async {
    final isLoggedIn = await _checkLoginStatus();
    if (isLoggedIn) {
      await ref
          .read(tenantEnquiriesProvider.notifier)
          .initializeData(context: context);
    }
  }

  Future<bool> _checkLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final isLoggedIn = prefs.getBool('isLoggedIn') ?? false;

    if (!isLoggedIn) {
      Get.to(
        LoginSignup(onBackPressed: _navigateToDashboard),
        transition: Transition.rightToLeft,
        duration: const Duration(milliseconds: 500),
      );
    }

    return isLoggedIn;
  }

  void _navigateToDashboard() {
    Get.off(
      const NewDashBoard(isRegistered: false, isTenant: false, isOwner: false),
      transition: Transition.rightToLeft,
      duration: const Duration(milliseconds: 500),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(tenantEnquiriesProvider);

    return widget.isLoggedIn == false
        ? const CustomLoader()
        : Scaffold(
            appBar: AppBar(
              backgroundColor: Colors.white,
              title: const Text(
                'My Enquiries',
                style: TextStyle(fontSize: 20),
              ),
              automaticallyImplyLeading: false,
              leading:
                  // widget.isBottomMenu
                  //     ? null
                  //     :
                  IconButton(
                      icon: const Icon(Icons.arrow_back_ios),
                      onPressed: () {
                        if (widget.onBack != null) {
                          widget.onBack!();
                        } else {
                          Navigator.pop(context);
                        }
                      }),
              actions: [
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 3),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.app_primary_color),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton2<String>(
                        value: selectedValue,
                        isExpanded: false,
                        buttonStyleData: const ButtonStyleData(
                          height: 20,
                          width: 100,
                          padding: EdgeInsets.symmetric(horizontal: 8),
                        ),
                        dropdownStyleData: DropdownStyleData(
                          maxHeight: 200,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            color: Colors.white,
                          ),
                        ),
                        menuItemStyleData: const MenuItemStyleData(
                          height: 30,
                        ),
                        style:
                            const TextStyle(fontSize: 14, color: Colors.black),
                        iconStyleData: const IconStyleData(
                          icon: Icon(Icons.arrow_drop_down, size: 18),
                        ),
                        items: items.map((value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Text(value,
                                style: const TextStyle(fontSize: 14)),
                          );
                        }).toList(),
                        onChanged: (newValue) {
                          setState(() => selectedValue = newValue!);
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),
            body: Stack(
              children: [
                if (state.isLoading)
                  const CustomLoader()
                else
                  _buildContent(state),
                if (state.isSecondaryLoading) _buildLoadingOverlay(),
              ],
            ),
          );
  }

  Widget _buildContent(TenantEnquiriesState state) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        child: (state.verificationList == null ||
                state.verificationList?.pg == null ||
                state.verificationList!.pg!.all.isEmpty)
            ? _buildNoListingFoundView()
            : _buildVerificationList(state.verificationList!.pg!),
      ),
    );
  }

  Widget _buildNoListingFoundView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.15,
          ),
          Image.asset(
            'assets/no_enquiry.webp',
            height: 300,
          ),
          Text(
            "No Enquiries submitted yet.",
            style: GoogleFonts.nunito(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVerificationList(Commercial pgVerificationList) {
    List<Pending> currentList = [];

    if (selectedValue == "All") {
      currentList = pgVerificationList.all;
    } else if (selectedValue == "Processing") {
      currentList = pgVerificationList.pending;
    } else if (selectedValue == "Query") {
      currentList = pgVerificationList.rejected;
    } else if (selectedValue == "Accepted") {
      currentList = pgVerificationList.accepted;
    } else if (selectedValue == "Rejected") {
      currentList = pgVerificationList.noaction;
    }
    // currentList.sort((a, b) => (b.verification!.createdAt ?? DateTime.now())
    //     .compareTo(a.verification!.createdAt ?? DateTime.now()));

    if (currentList.isEmpty) return _buildNoListingFoundView();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListView.separated(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          itemCount: currentList.length,
          separatorBuilder: (context, index) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final verificationItem = currentList[index];
            return _buildVerificationItem(verificationItem);
          },
        ),
        const SizedBox(height: 10),
      ],
    );
  }

  Widget _buildVerificationItem(Pending verificationItem) {
    return VerifyContainer(
      onCallUser: () => _handleCallUser(verificationItem),
      onViewPropertyInfo: () => _navigateToPropertyDetails(verificationItem),
      title: "",
      verification: verificationItem,
      tenant: true,
      reSubmitInfo: verificationItem.verification!.resubmitInfoList,
      onTap: () => _navigateToPropertyDetails(verificationItem),
      onResendVerification: () => _handleResendVerification(verificationItem),
      onViewRejectionMessage: () => _showRejectionMessage(verificationItem),
      onResubmitVerifiaction: () =>
          _handleResubmitVerification(verificationItem),
      onDelete: () => _showDeleteConfirmation(verificationItem),
      resubmitCount: verificationItem.verification!.resubmitcount ?? 0,
    );
  }

  Widget _buildLoadingOverlay() {
    return const Stack(
      children: [
        Opacity(
          opacity: 0.4,
          child: ModalBarrier(dismissible: false, color: Colors.black),
        ),
        Center(
          child: CircularProgressIndicator(color: AppColors.app_primary_color),
        ),
      ],
    );
  }

  Future<void> _handleCallUser(Pending verificationItem) async {
    final mobile = await ref
        .read(pgDetailProvider.notifier)
        .getMobileNo(verificationItem.verification!.propertyId!);
    if (mobile?.user?.mobileNo != null) {
      _makePhoneCall(mobile!.user!.mobileNo!);
    }
  }

  void _navigateToPropertyDetails(Pending verificationItem) {
    final verification = verificationItem.verification!;
    Get.to(
      PgDetailsViewScreen(
        propertyId: verification.propertyId!,
        userType: 1,
        isLoggedIn: true,
        verificationId: verification.id,
      ),
      transition: Transition.rightToLeft,
      duration: const Duration(milliseconds: 500),
    );
  }

  Future<void> _handleResendVerification(Pending verificationItem) async {
    await ref
        .read(tenantEnquiriesProvider.notifier)
        .resendVerification(verificationItem.verificationId!, context);
  }

  void _showRejectionMessage(Pending verificationItem) {
    final verification = verificationItem.verification!;
    final title = (verification.status == 2 || verification.status == 0)
        ? "Detail query"
        : "Rejected reason";
    _showMessageDialog(title, verification.rejectReason);
  }

  Future<void> _handleResubmitVerification(Pending verificationItem) async {
    final verification = verificationItem.verification!;
    final propertyData = await ref
        .read(pgDetailProvider.notifier)
        .getMobileNo(verification.propertyId!);

    await _showVerificationBottomModal(
      context,
      verification.propertyId!,
      verification.property!.category!,
      verificationItem.verificationId!,
      verification.resubmitcount ?? 0,
      propertyData?.roomCategory ?? [],
      verificationItem,
    );
    ref.read(tenantEnquiriesProvider.notifier).fetchVerificationList();
  }

  void _showDeleteConfirmation(Pending verificationItem) {
    modals.showDeleteConfirmationDialog(
      context: context,
      title: 'Confirm Delete',
      content: 'Are you sure you want to delete this enquiry?',
      onDelete: () => ref
          .read(tenantEnquiriesProvider.notifier)
          .deleteVerification(verificationItem.verificationId!, context),
    );
  }

  void _showMessageDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        surfaceTintColor: Colors.white,
        backgroundColor: Colors.white,
        actionsAlignment: MainAxisAlignment.center,
        title: Text(title, style: AppTextStyles.heading16),
        content: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4.0),
            color: Colors.grey.withOpacity(0.2),
          ),
          child: SingleChildScrollView(
            child: Text(message, style: AppTextStyles.heading16),
          ),
        ),
        actions: [
          SizedBox(
            width: 120,
            height: 48,
            child: CustomButtons(
              title: "Close",
              secondaryColor: true,
              buttonTypeOutline: false,
              borderPriColor: false,
              onPress: () => Navigator.pop(context),
              buttonfullwidth: true,
            ),
          ),
        ],
      ),
    );
  }

  void _makePhoneCall(String number) async {
    final phoneNumber = 'tel:+91$number';
    if (await canLaunch(phoneNumber)) {
      await launch(phoneNumber);
    } else {
      _showSnackBar('Could not launch $phoneNumber');
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _showVerificationBottomModal(
    BuildContext context,
    int propertyId,
    String propertyCategory,
    int verificationId,
    int resubmitCount,
    List<String> roomCategory,
    Pending verificationItem,
  ) async {
    await ref
        .read(tenantEnquiriesProvider.notifier)
        .fetchViewProfileData(verificationId, context);
    final state = ref.read(tenantEnquiriesProvider);

    showModalBottomSheet(
      backgroundColor: Colors.transparent,
      context: context,
      isScrollControlled: true,
      isDismissible: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(0.0)),
      ),
      builder: (context) => VerifyPreview(
        category: propertyCategory,
        isResubmit: true,
        ishandleShow: false,
        isFreeze: false,
        isHighlight: true,
        propertyroomCategry: roomCategory,
        propertyId: propertyId,
        userId: state.viewProfile!.data!.userdetails!.id!,
        verification: verificationItem,
        resubmitCount: resubmitCount,
        onReSubmitCalculation: () =>
            ref.read(tenantEnquiriesProvider.notifier).fetchVerificationList(),
        savedVerificationData: state.savedVerificationData,
      ),
    );
  }
}
