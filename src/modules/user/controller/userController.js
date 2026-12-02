
import { BadRequestError } from "../../../middleware/ErrorHandler.js";
import { getUserProfileServcie, updateUserProfileService,createUserAddressService,getUserAllAddressesService,getSingleAddressService,updateUserAddressService,
    deleteUserAddressService,setDefaultAddressService,
getmyOrderService} from "../service/userService.js";
import { submitReviewService } from "../service/submitReview.js";
export const getUserProfile = async (req, res) => {

    const userId = req.user.id;
    // Fetch user profile from database using userId
    const userProfile= await getUserProfileServcie(userId);
    res.status(200).json({
        success: true,
        data: userProfile,
    })
}

export const updateUserProfile = async(req,res)=>{
    
    const userId = req.user.id;
    const {name,email,dob,dietary_pref,fitness_goal} = req.body;
    console.log("Received update request for userId:", userId, "with data:", { name, email,dietary_pref,fitness_goal,dob });
    const updatedProfile = await updateUserProfileService(userId,{name,email,dietary_pref,fitness_goal,dob });
    res.status(200).json({
        success: true,
        data: updatedProfile,
    })

}

export const getUserAllAddresses = async(req,res)=>{
    const userId= req.user.id;
    // Fetch user addresses from database using userId
    const allAddresses = await getUserAllAddressesService(userId);
    res.status(200).json({
        success: true,
        data: allAddresses,
    });
}
export const createUserAddress = async(req,res)=>{
  
    const userId= req.user.id;
    const addressData = req.body;
    const newAddress = await createUserAddressService(userId,addressData);
    res.status(200).json({
        success: true,
        data: newAddress,
    });
}

export const getSingleAddress = async(req,res)=>{
    const userId= req.user.id;
    const {addressId} = req.params;
    const address = await getSingleAddressService(userId,addressId);
    res.status(200).json({
        success: true,
        data: address,
    });
}
export const updateUserAddress = async(req,res)=>{
    const userId= req.user.id;
    const {addressId} = req.params;
    const updatedData = req.body;
    const updatedAddress = await updateUserAddressService(userId, addressId, updatedData);
    res.status(200).json({
        success: true,
        data: updatedAddress,
    });
}
export const deleteUserAddress = async(req,res)=>{
    const userId= req.user.id;
    const {addressId} = req.params;
    // Fetch user addresses from database using userId
    await deleteUserAddressService(userId, addressId);
    res.status(200).json({
        success: true,
        message:"Address deleted successfully",
    });
}

export const setDefaultAddress = async(req,res)=>{
      const {addressId} = req.params;
    const data = await setDefaultAddressService(req.user.id,addressId)
    res.status(200).json({
        success:true,
        message:"Address set to default",
        data

    })
}

// ORDERS
export const getmyOrders = async (req,res)=>{
    const userId = req.user.id;
    const allOrders = await getmyOrderService(userId,req.query);
    res.status(200).json({
        success:true,
        data:allOrders.rows,
        pagination:allOrders.pagination,
        total:allOrders.total
    })
}


// SUBMIT REVIEW
export const  submitReview = async(req,res)=>{
    const { orderId, dishes, delivery, review } = req.body;
    const userId = req.user.id;
    const items = (dishes || []).filter(dish => dish.stars > 0).map(dish => ({
        orderItemId: dish.dishId,
        rating: dish.stars,
        review,
    }));
    const driver = delivery?.stars > 0 ? { rating: delivery.stars, review } : null;

    if(!orderId || !userId ){
        throw BadRequestError("Missing required fields")
    }

    const result = await submitReviewService(orderId, userId, items,driver);
    res.status(200).json({
        success:true,
        ...result
    })
}


