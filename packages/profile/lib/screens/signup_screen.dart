import 'package:core/core.dart';
import 'package:core/data/data.dart';
import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/services.dart' show TextInputAction;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../widgets/login_branding.dart';
import '../widgets/signup_field_input.dart';
import 'auth_redirect_helper.dart';

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _values = <String, Object?>{};
  final _fieldErrors = <String, String>{};
  final _fieldKeys = <String, GlobalKey>{};
  final _noticeKey = GlobalKey();
  String? _error;
  bool _submitting = false;
  bool _obscurePassword = true;
  static const _originalFields = [
    'username',
    'email',
    'phone',
    'country_code',
    'password',
  ];
  static final _loadingFields = [
    for (final (order, id) in _originalFields.indexed)
      RegistrationField(
        id: id,
        label: id,
        type: switch (id) {
          'email' => RegistrationFieldType.email,
          'phone' => RegistrationFieldType.phone,
          'country_code' => RegistrationFieldType.select,
          'password' => RegistrationFieldType.password,
          _ => RegistrationFieldType.text,
        },
        required: false,
        order: order,
        options: const [],
      ),
  ];
  bool _accountCreated = false;
  bool _smsVerified = false;
  String? _smsUsername;
  String _smsCode = '';

  Object? _valueFor(RegistrationField field) {
    if (_values.containsKey(field.id)) return _values[field.id];
    if (field.id == 'country_code') {
      if (field.options.any((option) => option.value == 'IN')) return 'IN';
      return field.options.firstOrNull?.value;
    }
    return null;
  }

  void _setValue(String id, Object? value) {
    setState(() {
      _values[id] = value;
      _fieldErrors.remove(id);
    });
  }

  void _showLogin() {
    if (!_accountCreated && context.canPop()) {
      context.pop();
    } else {
      final redirect = resolveAuthRedirectTarget(context);
      context.go('/login?redirect=${Uri.encodeComponent(redirect)}');
    }
  }

  Future<void> _submit(List<RegistrationField> fields) async {
    if (_submitting || _accountCreated) return;
    FocusScope.of(context).unfocus();

    final l10n = L10n.of(context);
    final standard = <String, String>{};
    final custom = <String, Object>{};
    final uploads = <String, RegistrationUpload>{};
    final errors = <String, String>{};
    for (final field in fields) {
      final raw = _valueFor(field);
      final value =
          raw is String && field.type != RegistrationFieldType.password
          ? raw.trim()
          : raw;
      final empty =
          value == null ||
          value == '' ||
          (value is List && value.isEmpty) ||
          (field.type == RegistrationFieldType.decision && value != true);
      if (field.required && empty) {
        errors[field.id] = l10n.loginRequiredError;
      } else if (field.type == RegistrationFieldType.decision) {
        custom[field.id] = value == true;
      } else if (!empty) {
        if (field.isUpload) {
          uploads[field.id] = value as RegistrationUpload;
        } else if (field.isCustom) {
          custom[field.id] = value;
        } else {
          standard[field.id] = value as String;
        }
      }
    }

    setState(() {
      _error = null;
      _fieldErrors
        ..clear()
        ..addAll(errors);
      _submitting = errors.isEmpty;
    });
    if (errors.isNotEmpty) {
      _revealErrors(fields);
      return;
    }

    final redirect = resolveAuthRedirectTarget(context);
    final requireSms =
        ref.read(instituteSettingsProvider)?.signupRequiresSmsVerification ??
        false;
    try {
      await ref
          .read(authProvider.notifier)
          .register(
            username: standard['username']!,
            email: standard['email']!,
            password: standard['password']!,
            phone: standard['phone'],
            countryCode: standard['country_code'],
            firstName: standard['first_name'],
            customFields: custom,
            uploads: uploads,
            signInAfterRegistration: !requireSms,
          );
      if (!mounted) return;
      if (requireSms) {
        setState(() {
          _values.clear();
          _accountCreated = true;
          _smsUsername = standard['username'];
        });
        _revealErrors(fields);
      } else {
        context.go(redirect);
      }
    } on RegistrationSignInException {
      if (!mounted) return;
      setState(() {
        _values.clear();
        _accountCreated = true;
      });
      _revealErrors(fields);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _applyServerErrors(fields, error));
      _revealErrors(fields);
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = l10n.loginErrorGenericRequest);
      _revealErrors(fields);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<void> _verifySms() async {
    final username = _smsUsername;
    if (username == null || _submitting) return;
    final code = _smsCode.trim();
    final l10n = L10n.of(context);
    if (code.isEmpty) {
      setState(() => _error = l10n.loginRequiredError);
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _error = null;
      _submitting = true;
    });
    try {
      await ref
          .read(authProvider.notifier)
          .verifyRegistration(username: username, code: code);
      if (mounted) {
        setState(() {
          _smsUsername = null;
          _smsCode = '';
          _smsVerified = true;
        });
      }
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _applyServerErrors(List<RegistrationField> fields, ApiException error) {
    final data = error.data;
    if (data is! Map || error.type != ApiErrorType.badRequest) {
      _error = error.message;
      return;
    }

    final ids = fields.map((field) => field.id).toSet();
    final general = <String>[];
    void collect(Map<dynamic, dynamic> values) {
      for (final entry in values.entries) {
        final value = entry.value;
        final message = switch (value) {
          String value => value,
          List values => values.whereType<String>().join('\n'),
          _ => '',
        };
        if (message.isEmpty) continue;
        final key = entry.key.toString();
        if (ids.contains(key)) {
          _fieldErrors[key] = message;
        } else {
          general.add(message);
        }
      }
    }

    collect(data);
    final custom = data['custom_fields'];
    if (custom is Map) collect(custom);
    if (general.isNotEmpty || _fieldErrors.isEmpty) {
      _error = general.isEmpty ? error.message : general.join('\n');
    }
  }

  void _revealErrors(List<RegistrationField> fields) {
    final first = fields
        .where((field) => _fieldErrors.containsKey(field.id))
        .firstOrNull;
    final key = first == null ? _noticeKey : _fieldKeys[first.id];
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final fieldContext = key?.currentContext;
      if (mounted && fieldContext != null) {
        Scrollable.ensureVisible(fieldContext, alignment: 0.1);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final form = ref.watch(registrationFormProvider);
    final design = Design.of(context);
    final l10n = L10n.of(context);

    return AppShell(
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: design.spacing.md),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const LoginBranding(),
                    SizedBox(height: design.spacing.xxl),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: design.colors.card,
                        borderRadius: design.radius.card,
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(design.spacing.lg),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            AppSemantics.header(
                              label: l10n.loginSignUpTitle,
                              child: AppText.display(l10n.loginSignUpTitle),
                            ),
                            if (!_accountCreated) ...[
                              SizedBox(height: design.spacing.sm),
                              Wrap(
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  AppText.cardTitle(
                                    l10n.loginAlreadyHaveAccount,
                                    color: design.colors.textSecondary,
                                  ),
                                  AppSemantics.button(
                                    label: l10n.loginButton,
                                    onTap: _submitting ? null : _showLogin,
                                    child: GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onTap: _submitting ? null : _showLogin,
                                      child: AppText.cardTitle(
                                        l10n.loginButton,
                                        color: design.colors.primary,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: design.spacing.xl),
                            ],
                            if (_smsUsername != null)
                              _buildSmsVerification()
                            else if (_accountCreated) ...[
                              SizedBox(height: design.spacing.md),
                              AppText.body(
                                _smsVerified
                                    ? l10n.signupPhoneVerified
                                    : l10n.signupAccountCreated,
                                key: _noticeKey,
                              ),
                              SizedBox(height: design.spacing.xl),
                              AppButton.primary(
                                label: l10n.loginButton,
                                onPressed: _showLogin,
                              ),
                            ] else
                              form.when(
                                loading: _buildLoadingForm,
                                error: (error, _) => AppErrorView(
                                  error: error,
                                  onRetry: () =>
                                      ref.invalidate(registrationFormProvider),
                                ),
                                data: (fields) => _buildForm(fields),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSmsVerification() {
    final design = Design.of(context);
    final l10n = L10n.of(context);
    return Column(
      key: _noticeKey,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(height: design.spacing.md),
        AppText.body(l10n.signupSmsInstructions),
        SizedBox(height: design.spacing.md),
        AppTextField(
          label: l10n.signupSmsCode,
          errorText: _error,
          keyboardType: TextInputType.number,
          autofillHints: const [AutofillHints.oneTimeCode],
          readOnly: _submitting,
          onChanged: (code) => setState(() {
            _smsCode = code;
            _error = null;
          }),
          onSubmitted: (_) => _verifySms(),
        ),
        SizedBox(height: design.spacing.md),
        AppButton.primary(
          label: l10n.loginVerify,
          loading: _submitting,
          onPressed: _verifySms,
        ),
      ],
    );
  }

  Widget _buildLoadingForm() {
    final colors = Design.of(context).colors;
    return Semantics(
      label: L10n.of(context).labelLoading,
      liveRegion: true,
      child: ExcludeSemantics(
        child: ExcludeFocus(
          child: Skeletonizer(
            effect: MotionPreferences.shouldAnimate(context)
                ? ShimmerEffect(
                    baseColor: colors.skeleton,
                    highlightColor: colors.onSkeleton,
                  )
                : SolidColorEffect(color: colors.skeleton),
            child: _buildForm(_loadingFields, loading: true),
          ),
        ),
      ),
    );
  }

  Widget _buildForm(List<RegistrationField> fields, {bool loading = false}) {
    final design = Design.of(context);
    final l10n = L10n.of(context);
    final byId = {for (final field in fields) field.id: field};
    final ordered = [
      for (final id in _originalFields) ?byId[id],
      ...fields.where((field) => !_originalFields.contains(field.id)),
    ];
    return AutofillGroup(
      onDisposeAction: AutofillContextAction.cancel,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_error case final error? when !loading)
            Padding(
              key: _noticeKey,
              padding: EdgeInsets.only(bottom: design.spacing.md),
              child: Semantics(
                liveRegion: true,
                child: Container(
                  padding: EdgeInsets.all(design.spacing.sm),
                  decoration: BoxDecoration(
                    color: design.colors.error.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(design.radius.sm),
                  ),
                  child: AppText.label(error, color: design.colors.error),
                ),
              ),
            ),
          AbsorbPointer(
            absorbing: _submitting,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final field in ordered)
                  if (field.id != 'country_code' || !byId.containsKey('phone'))
                    Padding(
                      key: loading
                          ? null
                          : _fieldKeys.putIfAbsent(field.id, GlobalKey.new),
                      padding: EdgeInsets.only(bottom: design.spacing.md),
                      child: _originalFields.contains(field.id)
                          ? _buildOriginalField(
                              field,
                              byId['country_code'],
                              loading: loading,
                            )
                          : SignupFieldInput(
                              field: field,
                              value: _valueFor(field),
                              error: _fieldErrors[field.id],
                              onChanged: (value) => _setValue(field.id, value),
                            ),
                    ),
              ],
            ),
          ),
          SizedBox(height: design.spacing.xl),
          if (_submitting && !loading)
            const Center(child: AppLoadingIndicator())
          else
            AppButton.primary(
              label: l10n.loginRegister,
              fullWidth: true,
              onPressed: loading ? null : () => _submit(ordered),
            ),
        ],
      ),
    );
  }

  Widget _buildOriginalField(
    RegistrationField field,
    RegistrationField? country, {
    required bool loading,
  }) {
    final design = Design.of(context);
    final l10n = L10n.of(context);
    final (label, hint, keyboard, autofill) = switch (field.id) {
      'username' => (
        l10n.loginSignupUsernameLabel,
        l10n.loginSignupUsernameHint,
        TextInputType.text,
        AutofillHints.newUsername,
      ),
      'email' => (
        l10n.loginEmailLabel,
        l10n.loginEmailHintId,
        TextInputType.emailAddress,
        AutofillHints.email,
      ),
      'phone' => (
        l10n.loginPhoneNumberLabel,
        l10n.loginPhoneNumberShortHint,
        TextInputType.phone,
        AutofillHints.telephoneNumberNational,
      ),
      'password' => (
        l10n.loginSetPasswordLabel,
        l10n.loginPasswordHint,
        TextInputType.text,
        AutofillHints.newPassword,
      ),
      _ => (l10n.loginCountryCodeLabel, '', TextInputType.text, ''),
    };
    final password = field.id == 'password';
    final input = AppTextField(
      label: '',
      hintText: hint,
      errorText: _fieldErrors[field.id],
      keyboardType: keyboard,
      autofillHints: [autofill],
      obscureText: password && _obscurePassword,
      textStyle: design.typography.labelBold,
      textInputAction: password ? TextInputAction.done : TextInputAction.next,
      onChanged: (value) => _setValue(field.id, value),
      suffixIcon: password
          ? AppSemantics.button(
              label: _obscurePassword
                  ? l10n.loginShowPassword
                  : l10n.loginHidePassword,
              onTap: _togglePassword,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _togglePassword,
                child: Icon(
                  _obscurePassword ? LucideIcons.eye : LucideIcons.eyeOff,
                  color: design.colors.textSecondary,
                  size: design.iconSize.md,
                ),
              ),
            )
          : null,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppText.cardTitle(label, color: design.colors.textSecondary),
        SizedBox(height: design.spacing.xs),
        if (field.id == 'country_code')
          _buildCountryPicker(field, loading: loading)
        else if (field.id == 'phone' && country != null)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: KeyedSubtree(
                  key: loading
                      ? null
                      : _fieldKeys.putIfAbsent(country.id, GlobalKey.new),
                  child: _buildCountryPicker(country, loading: loading),
                ),
              ),
              SizedBox(width: design.spacing.sm),
              Expanded(flex: 6, child: input),
            ],
          )
        else
          input,
      ],
    );
  }

  Widget _buildCountryPicker(RegistrationField field, {required bool loading}) {
    final design = Design.of(context);
    final l10n = L10n.of(context);
    final error = _fieldErrors[field.id];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 52,
          decoration: BoxDecoration(
            color: design.colors.card,
            borderRadius: BorderRadius.circular(design.radius.lg),
            border: Border.all(
              color: error == null ? design.colors.border : design.colors.error,
            ),
          ),
          child: loading
              ? Center(child: AppText.labelBold(l10n.loginCountryCodeHint))
              : Localizations.override(
                  context: context,
                  locale: const Locale('en'),
                  delegates: const [CountryLocalizations.delegate],
                  child: AppSemantics.button(
                    label: l10n.loginCountryCodeLabel,
                    child: CountryCodePicker(
                      key: const ValueKey('signup-country-code'),
                      initialSelection: _valueFor(field) as String?,
                      countryFilter: field.options
                          .map((option) => option.value)
                          .toList(),
                      onChanged: (country) => _setValue(field.id, country.code),
                      alignLeft: false,
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      textStyle: design.typography.labelBold.copyWith(
                        color: design.colors.textPrimary,
                      ),
                    ),
                  ),
                ),
        ),
        if (error != null) AppText.bodySmall(error, color: design.colors.error),
      ],
    );
  }

  void _togglePassword() {
    setState(() => _obscurePassword = !_obscurePassword);
  }
}
