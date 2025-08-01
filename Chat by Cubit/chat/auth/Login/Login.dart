import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:myapp/chat/auth/Register/register.dart';
import '../../ChatsScreen/ChatScreen.dart';
import '../../Component/AwesomeDialog.dart';
import '../../Component/Button.dart';
import '../../Component/logo.dart';
import '../../Component/text.dart';
import '../../Component/textForm.dart';
import 'login_cubit.dart';
class Login extends StatelessWidget {
   Login({super.key});
  var formstate = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {

    // ModalProgressHUD= widget for Loading
    return  BlocConsumer<LoginCubit,LoginState>(
      builder:(BuildContext context,state){
        final myCubitLogin = BlocProvider.of<LoginCubit>(context);
        return ModalProgressHUD(
          inAsyncCall: state is LoginLoading,
          child: Scaffold(
            appBar:AppBar(
              backgroundColor: Colors.blue,
            ),
            body:
            Padding(
              padding: const EdgeInsets.all(7.0),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Form(
                  key: formstate,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const customLogo(),
                      const customText(title: 'Login ', fontSize: 25,),
                      const Text( 'login to continue using app ',
                        style:TextStyle(
                            color: Colors.grey
                        ) ,
                      ),
                      const SizedBox(height: 18,),
                      const customText(title: 'Email', fontSize: 20,),
                      customTextForm(prefixIcon: const Icon(Icons.email_outlined), validator: 'please Entre your email ', hintText: 'Entre your email', myController: myCubitLogin.email,),
                      const customText(title: 'Password', fontSize: 18,),
                      TextFormField(
                        textInputAction: TextInputAction.done,
                        controller: myCubitLogin.password,
                        validator: (value){
                          if (value!.isEmpty){
                            return 'please entre your password ';
                          }
                          return null;
                        },
                        // to login with enter
                        onFieldSubmitted: ( value)async
                        {
                        if (formstate.currentState != null && formstate.currentState!.validate()) {

                        // if fields is not empty ?
                          // لو حابب تخلي المستخدم يقدر يضغط Enter في أي مكان بدون ما يحصل كراش، لازم تتأكد إن formstate مش null:
                          await myCubitLogin.signInWithEmailAndPassword(context);
                        }

                        },
                        obscureText: myCubitLogin.isPassword,
                        maxLength: 25,
                        keyboardType: TextInputType.visiblePassword,
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.password),
                          suffixIcon: IconButton(onPressed: (){
                            myCubitLogin.togglePasswordVisibility();
                          },
                            icon: myCubitLogin.isPassword== true ? const Icon(Icons.remove_red_eye): const Icon(Icons.visibility_off)  ,
                          ),                      // when u press
                          focusedBorder:  OutlineInputBorder(
                            borderRadius: BorderRadius.circular(50),
                            borderSide: const BorderSide(
                              color: Colors.blue,
                              width: 3,
                            ),
                          ),
                          hintText: 'Entre your password',
                          hintStyle: const TextStyle(fontSize: 14),
                          helperStyle: const TextStyle(color: Colors.grey,fontSize: 14),
                          filled: true,
                          fillColor: Colors.white,
                          border:
                          OutlineInputBorder(
                            borderRadius: BorderRadius.circular(30),
                            borderSide: const BorderSide(color: Colors.grey),
                          ),
                          enabled: true,
                          enabledBorder:  OutlineInputBorder(
                            borderRadius: BorderRadius.circular(30),
                            borderSide: const BorderSide(color: Colors.green),
                          ),
                        ),
                      ),
                      Container(
                        alignment: Alignment.topRight,
                        child:
                        TextButton(onPressed: () async {
                          await myCubitLogin.sendPasswordResetEmail(context);
                        },
                            child: const Text(' Forget Password ? ',
                              style:TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.red
                              ) ,)
                        ),
                      ),
                      customButton(
                        onPressed: ()async{
                          if (formstate.currentState!.validate()) {
                            await myCubitLogin.signInWithEmailAndPassword(context);
                          }
                        },
                        color: Colors.blue
                        , text: 'Login',
                      ),
                      const SizedBox(height: 20,),
                      customButton(
                        onPressed: (){
                          myCubitLogin.signInWithGoogle(context);
                        },
                        color: Colors.red
                        , text: 'Login with Google',
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const customText(
                            title: 'Dont have an account ?',
                            fontSize: 14,
                          ),
                          TextButton(
                            onPressed: () {
                              Get.offAll(Register());
                              // Get.offAll(() => BlocProvider.value(
                              //   value: BlocProvider.of<RegisterCubit>(context),
                              //   child:  Register(),
                              // )
                              // );
                            },
                            child: const Text('Register'),
                          )

                        ],
                      )
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      } ,
      listener: (BuildContext context, state) async {
        if (state is LoginFailure) {
          print("🔥 Error message: ${state.error}");
          await customDialog(context, 'Error', state.error, DialogType.error);
        }
        if (state is LoginEmailNotVerified){
          await customDialog(context, 'warning', 'Check your email and verify it', DialogType.warning);
        }
        if (state is LoginSuccess) {
          Get.offAll(() => ChatPage());
        }
      },
    );
  }
}